import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

/// Progress callback: fraction is 0.0–1.0, message is a short status string.
typedef DbProgressCallback = void Function(double? fraction, String message);

class DatabaseService {
  static Database? _database;

  static bool get isInitialized => _database != null;

  static Database get database {
    if (_database == null) {
      throw Exception(
        "Database not initialized. Call DatabaseService.initialize() first.",
      );
    }
    return _database!;
  }

  static const String _apiBase = 'https://wasfa.ozone-ac.com';
  static const String _dbFileName = 'drug_interactions.db';
  static const String _versionFileName = 'db_version.txt';

  static Future<void> initialize({DbProgressCallback? onProgress}) async {
    if (_database != null) return;

    final docDir = await getApplicationDocumentsDirectory();
    final dbPath = join(docDir.path, _dbFileName);
    final versionPath = join(docDir.path, _versionFileName);
    final dbFile = File(dbPath);

    onProgress?.call(null, 'Checking for updates...');

    final localVersion = await _readLocalVersion(versionPath);
    final remote = await _fetchRemoteManifest();

    if (remote == null) {
      if (!await dbFile.exists()) {
        throw Exception(
          'No local database and cannot reach server to download one.',
        );
      }
      onProgress?.call(1.0, 'Using local database');
    } else if (localVersion == null ||
        remote.version.compareTo(localVersion) > 0) {
      await _downloadAndReplace(remote, dbPath, versionPath, onProgress);
    } else {
      onProgress?.call(1.0, 'Database is up to date');
    }

    onProgress?.call(1.0, 'Opening database...');
    _database = await openDatabase(dbPath, version: 1);
  }

  static Future<void> _downloadAndReplace(
    _RemoteManifest remote,
    String dbPath,
    String versionPath,
    DbProgressCallback? onProgress,
  ) async {
    final tempDir = await getTemporaryDirectory();
    final tempZipPath = join(tempDir.path, 'download.db.zip');
    final tempZipFile = File(tempZipPath);

    // 1. Stream download, reporting progress against sizeBytes
    onProgress?.call(0.0, 'Downloading database...');
    final request = http.Request('GET', Uri.parse('$_apiBase${remote.dbUrl}'));
    final streamed = await request.send().timeout(const Duration(minutes: 10));
    if (streamed.statusCode != 200) {
      throw Exception('Download failed: HTTP ${streamed.statusCode}');
    }

    final total = remote.sizeBytes;
    var received = 0;
    final sink = tempZipFile.openWrite();
    await for (final chunk in streamed.stream) {
      sink.add(chunk);
      received += chunk.length;
      if (total > 0) {
        onProgress?.call(
          (received / total).clamp(0.0, 0.85), // reserve 0.85–1.0 for extract
          'Downloading database... ${_formatBytes(received)} / ${_formatBytes(total)}',
        );
      }
    }
    await sink.close();

    // 2. Verify SHA256
    onProgress?.call(0.86, 'Verifying download...');
    final actualHash = await _sha256OfFile(tempZipFile);
    if (actualHash != remote.sha256) {
      await tempZipFile.delete();
      throw Exception(
        'SHA256 mismatch: expected ${remote.sha256}, got $actualHash',
      );
    }

    // 3. Extract
    onProgress?.call(0.90, 'Extracting database...');
    final stagingPath = join(tempDir.path, 'staging.db');
    final inputStream = InputFileStream(tempZipPath);
    final archive = ZipDecoder().decodeStream(inputStream);
    var extracted = false;
    for (final file in archive) {
      if (file.isFile && file.name.endsWith('.db')) {
        final outputStream = OutputFileStream(stagingPath);
        file.writeContent(outputStream);
        outputStream.closeSync();
        extracted = true;
        break;
      }
    }
    inputStream.closeSync();
    await tempZipFile.delete();

    if (!extracted) {
      throw Exception('No .db file found inside downloaded archive');
    }

    // 4. Replace
    onProgress?.call(0.97, 'Installing database...');
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
    final liveFile = File(dbPath);
    if (await liveFile.exists()) {
      await liveFile.delete();
    }
    await File(stagingPath).copy(dbPath);
    await _writeLocalVersion(versionPath, remote.version);

    onProgress?.call(1.0, 'Database ready');
  }

  // ---------- Helpers ----------

  static Future<_RemoteManifest?> _fetchRemoteManifest() async {
    try {
      final res = await http
          .get(Uri.parse('$_apiBase/database/version'))
          .timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return null;
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      return _RemoteManifest(
        version: json['version'] as String,
        dbUrl: json['dbUrl'] as String,
        sha256: json['sha256'] as String,
        sizeBytes: json['sizeBytes'] as int,
      );
    } catch (_) {
      return null;
    }
  }

  static Future<String?> _readLocalVersion(String path) async {
    final f = File(path);
    if (!await f.exists()) return null;
    return (await f.readAsString()).trim();
  }

  static Future<void> _writeLocalVersion(String path, String version) async {
    await File(path).writeAsString(version, flush: true);
  }

  static Future<String> _sha256OfFile(File file) async {
    final digest = await sha256.bind(file.openRead()).first;
    return digest.toString();
  }

  static String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

class _RemoteManifest {
  final String version;
  final String dbUrl;
  final String sha256;
  final int sizeBytes;

  _RemoteManifest({
    required this.version,
    required this.dbUrl,
    required this.sha256,
    required this.sizeBytes,
  });
}
