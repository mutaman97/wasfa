import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:erx/app/app_localization.dart';
import 'package:erx/app/app_theme.dart';
import 'package:erx/utils/snackbar.dart';
import 'package:erx/widgets/background_bubbles.dart';
import 'package:erx/widgets/city_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class SignupScreen extends StatefulWidget {
  final String phoneNo;
  const SignupScreen({Key? key, required this.phoneNo}) : super(key: key);

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController _nameController = TextEditingController();

  // Doctor fields
  final TextEditingController _qualificationController =
      TextEditingController();

  // Pharmacist fields
  final TextEditingController _pharmacyNameController = TextEditingController();
  final TextEditingController _pharmacyAddressController =
      TextEditingController();

  // Shared city (all roles)
  String? _selectedCity;

  // Sudan cities list
  static const List<String> _sudanCities = [
    'khartoum',
    'omdurman',
    'khartoum_north',
    'port_sudan',
    'kassala',
    'el_obeid',
    'nyala',
    'wad_madani',
    'el_fasher',
    'atbara',
    'shendi',
    'ed_damazin',
    'kosti',
    'sennar',
    'el_geneina',
    'dongola',
    'merowe',
    'berber',
    'al_qadarif',
    'rabak',
    'singa',
    'dilling',
    'kadugli',
    'ed_daein',
    'umm_ruwaba',
    'tokar',
    'aroma',
    'halfa',
  ];

  bool _isLoading = false;

  /// Role read from the Firebase ID token's custom claim. `null` until the
  /// token is fetched; used to decide which extra fields to render.
  String? _role;

  // Mockup palette — mirrors the OTP screen so the flow feels continuous.
  static const Color _boxBg = Color(0xFFE9F7F0);
  static const Color _textDark = Color(0xFF1A1A1A);

  @override
  void initState() {
    super.initState();
    _loadRole();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _qualificationController.dispose();
    _pharmacyNameController.dispose();
    _pharmacyAddressController.dispose();
    super.dispose();
  }

  Future<void> _loadRole() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final token = await user.getIdTokenResult(false);
      final role = token.claims?['role'] as String?;
      if (mounted) setState(() => _role = role);
    } catch (_) {
      // If we can't read the role, leave _role null — the button is guarded.
    }
  }

  Future<void> _onNextPressed(BuildContext context) async {
    // 0. Validate everything before touching Firestore.
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      showAppSnack(context, 'Please enter your name', type: SnackType.warning);
      return;
    }

    if (_role == null || _role!.isEmpty) {
      showAppSnack(
        context,
        'No role assigned. Please log in again.',
        type: SnackType.danger,
      );
      return;
    }

    if (_role == 'doctor') {
      if (_qualificationController.text.trim().isEmpty) {
        showAppSnack(
          context,
          'Please enter your qualification',
          type: SnackType.warning,
        );
        return;
      }
    } else if (_role == 'pharmacist') {
      if (_pharmacyNameController.text.trim().isEmpty) {
        showAppSnack(
          context,
          'Please enter the pharmacy name',
          type: SnackType.warning,
        );
        return;
      }
      if (_pharmacyAddressController.text.trim().isEmpty) {
        showAppSnack(
          context,
          'Please enter the pharmacy address',
          type: SnackType.warning,
        );
        return;
      }
    }

    if (_selectedCity == null || _selectedCity!.isEmpty) {
      showAppSnack(context, 'Please select your city', type: SnackType.warning);
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 1. Build the payload for the role-specific collection.
      final Map<String, dynamic> payload = {
        'name': name,
        'phoneNo': widget.phoneNo,
        'city': _selectedCity,
      };

      if (_role == 'doctor') {
        payload['qualification'] = _qualificationController.text.trim();
      } else if (_role == 'pharmacist') {
        payload['pharmacyName'] = _pharmacyNameController.text.trim();
        payload['address'] = _pharmacyAddressController.text.trim();
      }

      // 2. Write to Firestore (merge so nothing else is overwritten).
      await FirebaseFirestore.instance
          .collection(_role!)
          .doc(widget.phoneNo)
          .set(payload, SetOptions(merge: true));

      // 3. Mirror the name into Firebase Auth.
      try {
        await FirebaseAuth.instance.currentUser?.updateDisplayName(name);
      } catch (e) {
        debugPrint('updateDisplayName failed (non-fatal): $e');
      }

      if (!context.mounted) return;

      // 3. Pop back to the root. AuthHandler / RoleRouter watch the Firestore
      // stream and will route to the correct home screen automatically once
      // the profile is complete. No manual navigation needed.
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      if (!context.mounted) return;
      showAppSnack(context, 'Something went wrong: $e', type: SnackType.danger);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Shared decoration for the boxed input fields, matching the OTP boxes.
  InputDecoration _fieldDecoration({
    required String hint,
    required Color focusColor,
    required Color hintColor,
    int maxLines = 1,
  }) {
    final colors = Theme.of(context).colorScheme;

    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.notoKufiArabic(
        fontSize: 16,
        color: hintColor.withValues(alpha: 0.3),
      ),
      filled: true,
      fillColor: colors.inputGrey,
      contentPadding: EdgeInsets.symmetric(
        horizontal: 18,
        vertical: maxLines > 1 ? 14 : 18,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: focusColor, width: 1.5),
      ),
    );
  }

  String _cityLabel(BuildContext context, String key) {
    final loc = AppLocalization.of(context);
    final fallback = key
        .split('_')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
    return loc?.getTranslatedValues('city_$key') ?? fallback;
  }

  /// Dropdown for selecting a Sudan city (shared across all roles).
  Widget _buildCityField() {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'City',
            style: GoogleFonts.notoKufiArabic(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: colors.textDefaultColor,
            ),
          ),
          const SizedBox(height: 10),
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: _isLoading
                ? null
                : () async {
                    final picked = await showCityPicker(
                      context: context,
                      cityKeys: _sudanCities,
                      labelFor: _cityLabel,
                      selectedKey: _selectedCity,
                    );
                    if (picked != null) {
                      setState(() => _selectedCity = picked);
                    }
                  },
            child: InputDecorator(
              decoration:
                  _fieldDecoration(
                    hint: 'Select your city',
                    focusColor: colors.territoryColor,
                    hintColor: colors.blackColor,
                  ).copyWith(
                    suffixIcon: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: colors.textLightColor,
                    ),
                  ),
              child: Text(
                _selectedCity == null
                    ? 'Select your city'
                    : _cityLabel(context, _selectedCity!),
                style: GoogleFonts.notoKufiArabic(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _selectedCity == null
                      ? colors.blackColor.withValues(alpha: 0.3)
                      : colors.blackColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: colors.backgroundColor,
      body: Stack(
        children: [
          const BackgroundBubbles(),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                const double topPad = 40;
                const double bottomPad = 24;
                final double minContentHeight =
                    (constraints.maxHeight - topPad - bottomPad).clamp(
                      0.0,
                      double.infinity,
                    );

                return SingleChildScrollView(
                  padding: const EdgeInsets.only(
                    left: 24,
                    right: 24,
                    top: topPad,
                    bottom: bottomPad,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: minContentHeight),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Top content group ────────────────────────────────
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: Text(
                                'Profile',
                                style: GoogleFonts.notoKufiArabic(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: colors.textDefaultColor,
                                ),
                              ),
                            ),
                            // const SizedBox(height: 18),

                            // Text(
                            //   'This is the name that will appear on your prescriptions and profile.',
                            //   style: GoogleFonts.notoKufiArabic(
                            //     fontSize: 14,
                            //     color: colors.textLightColor,
                            //     height: 1.4,
                            //   ),
                            // ),
                            const SizedBox(height: 28),

                            Text(
                              'Your Name',
                              style: GoogleFonts.notoKufiArabic(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: colors.textDefaultColor,
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Name field
                            TextField(
                              controller: _nameController,
                              keyboardType: TextInputType.name,
                              textCapitalization: TextCapitalization.words,
                              textInputAction:
                                  _role == 'patient' ||
                                      _role == 'assistant' ||
                                      _role == null
                                  ? TextInputAction.done
                                  : TextInputAction.next,
                              enabled: !_isLoading,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r"[\p{L}\s'\-]", unicode: true),
                                ),
                                LengthLimitingTextInputFormatter(60),
                              ],
                              style: GoogleFonts.notoKufiArabic(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: colors.blackColor,
                              ),
                              cursorColor: colors.territoryColor,
                              decoration: _fieldDecoration(
                                hint: 'e.g. Mohamed Ahmed',
                                focusColor: colors.territoryColor,
                                hintColor: colors.blackColor,
                              ),
                            ),

                            // ── Role-specific section ──────────────────────
                            if (_role == 'doctor') ...[
                              const SizedBox(height: 28),
                              Text(
                                'Your qualification',
                                style: GoogleFonts.notoKufiArabic(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: colors.textDefaultColor,
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                controller: _qualificationController,
                                keyboardType: TextInputType.text,
                                textCapitalization: TextCapitalization.words,
                                textInputAction: TextInputAction.done,
                                enabled: !_isLoading,
                                inputFormatters: [
                                  LengthLimitingTextInputFormatter(80),
                                ],
                                style: GoogleFonts.notoKufiArabic(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: colors.blackColor,
                                ),
                                cursorColor: colors.territoryColor,
                                decoration: _fieldDecoration(
                                  hint: 'e.g. MBBS, MD',
                                  focusColor: colors.territoryColor,
                                  hintColor: colors.blackColor,
                                ),
                              ),
                            ],

                            if (_role == 'pharmacist') ...[
                              const SizedBox(height: 28),
                              Text(
                                'Pharmacy name',
                                style: GoogleFonts.notoKufiArabic(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: colors.textDefaultColor,
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                controller: _pharmacyNameController,
                                keyboardType: TextInputType.text,
                                textCapitalization: TextCapitalization.words,
                                textInputAction: TextInputAction.next,
                                enabled: !_isLoading,
                                inputFormatters: [
                                  LengthLimitingTextInputFormatter(80),
                                ],
                                style: GoogleFonts.notoKufiArabic(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: colors.blackColor,
                                ),
                                cursorColor: colors.territoryColor,
                                decoration: _fieldDecoration(
                                  hint: 'e.g. Al Noor Pharmacy',
                                  focusColor: colors.territoryColor,
                                  hintColor: colors.blackColor,
                                ),
                              ),
                              const SizedBox(height: 28),

                              Text(
                                'Address',
                                style: GoogleFonts.notoKufiArabic(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: colors.textDefaultColor,
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                controller: _pharmacyAddressController,
                                keyboardType: TextInputType.multiline,
                                textInputAction: TextInputAction.newline,
                                maxLines: 3,
                                enabled: !_isLoading,
                                inputFormatters: [
                                  LengthLimitingTextInputFormatter(200),
                                ],
                                style: GoogleFonts.notoKufiArabic(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: colors.blackColor,
                                ),
                                cursorColor: colors.territoryColor,
                                decoration: _fieldDecoration(
                                  hint: 'Street, city',
                                  focusColor: colors.territoryColor,
                                  hintColor: colors.blackColor,
                                  maxLines: 2,
                                ),
                              ),
                            ],
                            const SizedBox(height: 20),

                            // City dropdown — all roles
                            _buildCityField(),
                          ],
                        ),

                        // ── Bottom button group ──────────────────────────────
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colors.territoryColor,
                              foregroundColor: colors.onPrimary,
                              elevation: 0,
                              minimumSize: const Size(double.infinity, 52),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(26),
                              ),
                            ),
                            onPressed: _isLoading
                                ? null
                                : () => _onNextPressed(context),
                            child: _isLoading
                                ? const SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2.2,
                                    ),
                                  )
                                : Text(
                                    'Next',
                                    style: GoogleFonts.nunito(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
