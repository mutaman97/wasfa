import 'package:erx/app/app_theme.dart';
import 'package:erx/models/onboard_page_model.dart';
import 'package:erx/screens/onboarding_screen.dart';
import 'package:erx/services/database_service.dart';
import 'package:erx/utils/svg_strings.dart';
import 'package:erx/widgets/background_bubbles.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

class SplashScreen3 extends StatefulWidget {
  const SplashScreen3({Key? key}) : super(key: key);

  @override
  State<SplashScreen3> createState() => _SplashScreen3State();
}

class _SplashScreen3State extends State<SplashScreen3> {
  bool _showLoading = false;
  double? _progress; // null → indeterminate
  String _status = '';

  @override
  void initState() {
    super.initState();
    _prepareAndNavigate();
  }

  Future<void> _prepareAndNavigate() async {
    // After the splash timer, show the loading panel if DB is not ready yet.
    Future.delayed(const Duration(milliseconds: 1100), () {
      if (mounted && !DatabaseService.isInitialized) {
        setState(() => _showLoading = true);
      }
    });

    try {
      await Future.wait([
        DatabaseService.initialize(
          onProgress: (fraction, message) {
            if (!mounted) return;
            setState(() {
              _progress = fraction;
              _status = message;
              _showLoading = true;
            });
          },
        ),
        Future.delayed(const Duration(milliseconds: 1100)),
      ]);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _showLoading = false;
        _status = '';
      });
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          title: const Text('Could not load database'),
          content: Text(
            'Please check your internet connection and try again.\n\n$e',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _prepareAndNavigate();
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
      return;
    }

    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.backgroundColor,
      body: Stack(
        children: [
          const BackgroundBubbles(),
          // Logo + hero text
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 14),
                        Hero(
                          tag: "e",
                          child: Transform.rotate(
                            angle: 8 * 22 / 7 / 180,
                            child: SvgPicture.string(
                              SvgStrings.logoE,
                              height: 40,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Hero(
                      tag: "pres",
                      child: Visibility(
                        child: Material(
                          color: Colors.transparent,
                          child: Text(
                            "wasfa",
                            style: GoogleFonts.nunito(
                              color: colors.textDefaultColor,
                              fontSize: 48,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Hero(
                  tag: "sub",
                  child: Material(
                    color: Colors.transparent,
                    child: Text(
                      "Sudan's first ever e-prescription app",
                      style: GoogleFonts.nunito(
                        color: colors.textDefaultColor,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Loading panel with progress bar
          if (_showLoading)
            Positioned(
              left: 32,
              right: 32,
              bottom: 60,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Determinate bar when we have a fraction, spinner otherwise
                  if (_progress == null)
                    SizedBox(
                      width: 40,
                      height: 40,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colors.territoryColor,
                      ),
                    )
                  else
                    Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: _progress,
                                  minHeight: 6,
                                  backgroundColor: colors.territoryColor
                                      .withValues(alpha: 0.15),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    colors.territoryColor,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${(_progress! * 100).round()}%',
                              style: TextStyle(
                                color: colors.textLightColor,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  const SizedBox(height: 12),
                  Text(
                    _status.isEmpty
                        ? "Setting things up for the first time..."
                        : _status,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: colors.textLightColor,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
