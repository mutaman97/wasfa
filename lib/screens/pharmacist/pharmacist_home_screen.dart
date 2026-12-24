import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:erx/app/app_localization.dart';
import 'package:erx/app/app_theme.dart';
import 'package:erx/screens/drug/drug_interactions_screen.dart';
import 'package:erx/screens/pharmacist/dispensed_prescriptions_screen.dart';
import 'package:erx/screens/pharmacist/pharmacist_profile_screen.dart';
import 'package:erx/screens/prescription_screen.dart';
import 'package:erx/utils/color_palette.dart';
import 'package:erx/utils/snackbar.dart';
import 'package:erx/utils/svg_strings.dart';
import 'package:erx/widgets/drawers/pharmacist_drawer.dart';
import 'package:erx/widgets/pharmacist_bottom_nav_bar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PharmacistHomeScreen extends StatefulWidget {
  const PharmacistHomeScreen({Key? key}) : super(key: key);

  @override
  State<PharmacistHomeScreen> createState() => _PharmacistHomeScreenState();
}

class _PharmacistHomeScreenState extends State<PharmacistHomeScreen> {
  final _nameStream = FirebaseFirestore.instance
      .collection("pharmacist")
      .doc(FirebaseAuth.instance.currentUser!.phoneNumber)
      .snapshots();

  final _manualCodeController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _manualCodeController.dispose();
    super.dispose();
  }

  // --- LOGIC TO FIND PRESCRIPTION BY DISPLAY ID ---
  Future<void> _retrievePrescription(String rawInput) async {
    String cleanId = rawInput
        .toUpperCase()
        .replaceAll('RX-', '')
        .replaceAll('-', '')
        .trim();

    if (cleanId.length != 8) {
      showAppSnack(
        context,
        "Invalid ID format. Must be 8 characters.",
        type: SnackType.warning,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final query = await FirebaseFirestore.instance
          .collection('prescription')
          .where('displayId', isEqualTo: cleanId)
          .limit(1)
          .get();

      if (query.docs.isEmpty) {
        showAppSnack(
          context,
          "Prescription not found.",
          type: SnackType.warning,
        );
        return;
      }

      final doc = query.docs.first;
      final data = doc.data();
      final patientData = data['patient'] as Map<String, dynamic>? ?? {};
      final generalInfo =
          patientData['generalInfo'] as Map<String, dynamic>? ?? {};

      if (mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => PrescriptionScreen(
              prescriptionId: doc.id,
              displayId: (data['displayId'] as String?) ?? cleanId,
              hospitalName: (data['hospital'] as String?) ?? 'Unknown Hospital',
              doctorName: (data['doctorName'] as String?) ?? 'Unknown Doctor',
              hospitalAddress: 'No address provided',
              prescriptionDate: data['dateTime'] != null
                  ? (data['dateTime'] as Timestamp).toDate().toString().split(
                      ' ',
                    )[0]
                  : 'Unknown Date',
              patientName:
                  (patientData['name'] as String?) ?? 'Unknown Patient',
              diagnosis: (data['diagnosis'] as String?),
              knownHistory: (data['knownHistory'] as String?),
              patientAge: int.tryParse(patientData['age']?.toString() ?? ''),
              patientBp: generalInfo['bp']?.toString(),
              patientWeight: int.tryParse(
                generalInfo['weight']?.toString() ?? '',
              ),
              patientTemp: int.tryParse(
                generalInfo['temperature']?.toString() ?? '',
              ),
            ),
          ),
        );
      }
    } catch (e) {
      showAppSnack(context, "Error: $e", type: SnackType.danger);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // --- QR SCANNER MODAL ---
  void _openScanner() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.black,
      isScrollControlled: true,
      builder: (context) {
        return SizedBox(
          height: MediaQuery.of(context).size.height * 0.7,
          child: Stack(
            children: [
              MobileScanner(
                onDetect: (capture) {
                  final List<Barcode> barcodes = capture.barcodes;
                  for (final barcode in barcodes) {
                    if (barcode.rawValue != null) {
                      Navigator.pop(context);
                      _retrievePrescription(barcode.rawValue!);
                      break;
                    }
                  }
                },
              ),
              Center(
                child: Container(
                  width: 250,
                  height: 250,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.greenAccent, width: 3),
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              Positioned(
                top: 40,
                left: 20,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 30),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              Positioned(
                bottom: 40,
                left: 0,
                right: 0,
                child: Center(
                  child: Text(
                    "Align QR code within the frame",
                    style: GoogleFonts.nunito(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: colors.secondaryColor,
      drawer: const PharmacistDrawer(),
      body: Stack(
        children: [
          SvgPicture.string(
            SvgStrings.homeScreenBackground,
            width: MediaQuery.of(context).size.width,
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                // Top Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Builder(
                        builder: (context) {
                          return GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => Scaffold.of(context).openDrawer(),
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: SizedBox(
                                height: 25,
                                width: 25,
                                child: SvgPicture.string(
                                  SvgStrings.hamburger,
                                  colorFilter: ColorFilter.mode(
                                    colors.textDefaultColor,
                                    BlendMode.srcIn,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      Row(
                        children: [
                          Transform.rotate(
                            angle: 8 * 22 / 7 / 180,
                            child: SvgPicture.string(
                              SvgStrings.logoE,
                              height: 38,
                            ),
                          ),
                          Text(
                            "wasfa",
                            style: GoogleFonts.nunito(
                              color: colors.textDefaultColor,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) =>
                                  const PharmacistProfileScreen(),
                            ),
                          );
                        },
                        child: SizedBox(
                          height: 35,
                          width: 35,
                          child: SvgPicture.string(SvgStrings.profile),
                        ),
                      ),
                    ],
                  ),
                ),

                // Greetings
                StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                  stream: _nameStream,
                  builder: (context, snapshot) {
                    if (snapshot.hasData) {
                      return Padding(
                        padding: const EdgeInsetsDirectional.only(
                          top: 30,
                          start: 25,
                        ),
                        child: Text(
                          "${AppLocalization.of(context)!.getTranslatedValues('hello') ?? 'Hello'} ${snapshot.data!.data()!['pharmacyName'] as String}!",
                          style: GoogleFonts.notoKufiArabic(
                            color: colors.textDefaultColor,
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),

                const SizedBox(height: 30),

                // Main Body
                Expanded(
                  child: Stack(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 25.0),
                        child: ClipRRect(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(34),
                            topRight: Radius.circular(34),
                          ),
                          child: Container(
                            height: double.infinity,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(34),
                                topRight: Radius.circular(34),
                              ),
                              color: colors.primaryColor,
                            ),
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.symmetric(
                                vertical: 40,
                                horizontal: 20,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    "Retrieve Prescription",
                                    style: GoogleFonts.nunito(
                                      color: colors.territoryColor,
                                      fontSize: 25,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 40),

                                  // 2. FALLBACK QR
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Divider(
                                          color: colors.textLightColor
                                              .withValues(alpha: 0.3),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                        ),
                                        child: Text(
                                          "OR ENTER MANUALLY ABOVE",
                                          style: GoogleFonts.nunito(
                                            color: colors.textLightColor,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Divider(
                                          color: colors.textLightColor
                                              .withValues(alpha: 0.3),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 40),

                                  // QR SCANNER
                                  GestureDetector(
                                    onTap: _openScanner,
                                    child: Container(
                                      width: double.infinity,
                                      height: 200,
                                      decoration: BoxDecoration(
                                        color: colors.secondaryColor.withValues(
                                          alpha: 0.5,
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: colors.territoryColor
                                              .withValues(alpha: 0.5),
                                          width: 2,
                                        ),
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.qr_code_scanner,
                                            size: 80,
                                            color: colors.territoryColor,
                                          ),
                                          const SizedBox(height: 15),
                                          Text(
                                            "Tap to Scan QR Code",
                                            style: GoogleFonts.nunito(
                                              color: colors.textDefaultColor,
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 40),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                      // ==========================================
                      // MANUAL INPUT FIELD (Moved to Top)
                      // ==========================================
                      Padding(
                        padding: const EdgeInsets.only(left: 20, right: 20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          height: 65,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: colors.secondaryColor,
                            boxShadow: [
                              BoxShadow(
                                color: colors.textDefaultColor.withValues(
                                  alpha: 0.3,
                                ),
                                blurRadius: 20,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              // Icon(Icons.search, color: colors.textLightColor),
                              const SizedBox(width: 15),
                              Expanded(
                                child: TextField(
                                  controller: _manualCodeController,
                                  textCapitalization:
                                      TextCapitalization.characters,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                      RegExp(r'[a-zA-Z0-9]'),
                                    ),
                                    TextInputFormatter.withFunction((
                                      oldValue,
                                      newValue,
                                    ) {
                                      String text = newValue.text
                                          .toUpperCase()
                                          .replaceAll('-', '');
                                      if (text.startsWith('RX'))
                                        text = text.substring(2);
                                      if (text.length > 8)
                                        text = text.substring(0, 8);

                                      String formatted = '';
                                      if (text.isNotEmpty) formatted += 'RX-';
                                      if (text.length <= 4) {
                                        formatted += text;
                                      } else {
                                        formatted +=
                                            '${text.substring(0, 4)}-${text.substring(4)}';
                                      }

                                      return TextEditingValue(
                                        text: formatted,
                                        selection: TextSelection.collapsed(
                                          offset: formatted.length,
                                        ),
                                      );
                                    }),
                                  ],
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    hintText: "RX-XXXX-XXXX",
                                    hintStyle: GoogleFonts.nunito(
                                      fontSize: 24,
                                      color: colors.textLightColor,
                                      letterSpacing: 1.5,
                                    ),
                                  ),
                                  style: GoogleFonts.nunito(
                                    fontSize: 24,
                                    color: colors.textDefaultColor,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.5,
                                  ),
                                  onSubmitted: (value) {
                                    if (value.isNotEmpty)
                                      _retrievePrescription(value);
                                  },
                                ),
                              ),
                              if (_isLoading)
                                const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              else
                                IconButton(
                                  icon: Icon(
                                    Icons.search_rounded,
                                    color: colors.territoryColor,
                                    size: 35,
                                  ),
                                  onPressed: () {
                                    if (_manualCodeController.text.isNotEmpty) {
                                      _retrievePrescription(
                                        _manualCodeController.text,
                                      );
                                    }
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),

                      // --- BOTTOM NAV BAR ---
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: PharmacistBottomNavBar(
                          currentIndex: 0,
                          onTap: (index) {
                            if (index == 0) {
                              // Already on Home, do nothing
                            } else if (index == 1) {
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const DispensedPrescriptionsScreen(),
                                ),
                              );
                            } else if (index == 2) {
                              Navigator.of(context, rootNavigator: true).push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const DrugInteractionsScreen(
                                        userType: "pharmacist",
                                      ),
                                ),
                              );
                            } else if (index == 3) {
                              Navigator.of(context, rootNavigator: true).push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const PharmacistProfileScreen(),
                                ),
                              );
                            }
                          },
                        ),
                      ),
                    ],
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
