import 'dart:convert';

import 'package:erx/app/app_localization.dart';
import 'package:erx/app/app_theme.dart';
import 'package:erx/screens/auth/otp_screen.dart';
import 'package:erx/utils/snackbar.dart';
import 'package:erx/widgets/background_bubbles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _phoneController = TextEditingController();

  String _countryCode = '+249';
  bool _isLoading = false;
  String? _phoneError;

  // Country options (flag emoji + dialing code)
  final List<Map<String, String>> _countries = const [
    {'flag': '🇸🇩', 'code': '+249'},
  ];

  static const _borderGrey = Color(0xFFD9D9D9);
  static const _textDark = Color(0xFF1A1A1A);
  static const _textMuted = Color(0xFF6B6B6B);

  /// Sudan mobile: 9 digits, first digit 9 (Zain) (MTN), or 1 (Sudani).
  static final RegExp _sudanPhoneRegex = RegExp(r'^[91]\d{8}$');

  /// True only when [code] is the Sudan dialing code.
  bool get _isSudan => _countryCode == '+249';

  /// Validates the raw (without country code) phone input.
  /// Returns an error message, or `null` if valid.
  String? _validatePhone(String raw) {
    final value = raw.trim();

    if (value.isEmpty) {
      return 'Please enter your phone number';
    }

    // Strip spaces / dashes / leading 0 the user might type out of habit.
    final digitsOnly = value.replaceAll(RegExp(r'[\s\-]'), '');
    final normalized = digitsOnly.startsWith('0')
        ? digitsOnly.substring(1)
        : digitsOnly;

    if (_isSudan) {
      if (!RegExp(r'^\d+$').hasMatch(digitsOnly)) {
        return 'Phone number must contain only digits';
      }
      if (normalized.length != 9) {
        return 'Phone number must be 9 digits';
      }
      if (!_sudanPhoneRegex.hasMatch(normalized)) {
        return 'Invalid Phone number. Must start with 9 or 1';
      }
      return null;
    }

    // Non-Sudan: basic sanity check (7–15 digits, E.164 allows up to 15).
    if (!RegExp(r'^\d+$').hasMatch(digitsOnly)) {
      return 'Phone number must contain only digits';
    }
    if (digitsOnly.length < 7 || digitsOnly.length > 15) {
      return 'Enter a valid phone number';
    }
    return null;
  }

  /// Returns the phone in the form the backend expects
  /// (no leading 0, just the 9 digits after the country code).
  String _normalizedLocalPhone() {
    final raw = _phoneController.text.trim().replaceAll(RegExp(r'[\s\-]'), '');
    return raw.startsWith('0') ? raw.substring(1) : raw;
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final error = _validatePhone(_phoneController.text);
    if (error != null) {
      setState(() => _phoneError = error);
      showAppSnack(context, error, type: SnackType.warning);
      return;
    }

    setState(() {
      _phoneError = null;
      _isLoading = true;
    });

    final fullPhone = '$_countryCode${_normalizedLocalPhone()}';

    try {
      final response = await http.post(
        Uri.parse('https://wasfa.ozone-ac.com/auth/send-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phone': fullPhone}),
      );

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 201) {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => OtpScreen(phoneNo: fullPhone)),
        );
      } else {
        showAppSnack(
          context,
          'Failed to send OTP. Try again.',
          type: SnackType.danger,
        );
      }
    } catch (_) {
      if (mounted) {
        showAppSnack(
          context,
          'Network error occurred.',
          type: SnackType.danger,
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _pickCountry() async {
    final selected = await showModalBottomSheet<Map<String, String>>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: _countries
              .map(
                (c) => ListTile(
                  leading: Text(
                    c['flag']!,
                    style: const TextStyle(fontSize: 24),
                  ),
                  title: Text(
                    c['code']!,
                    style: GoogleFonts.nunito(fontWeight: FontWeight.w700),
                  ),
                  onTap: () => Navigator.pop(context, c),
                ),
              )
              .toList(),
        ),
      ),
    );

    if (selected != null && mounted) {
      setState(() {
        _countryCode = selected['code']!;
        _phoneError = null; // re-validate on next submit
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Localizations.override(
      context: context,
      locale: const Locale('en'),
      delegates: const [
        AppLocalization.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      child: Builder(
        builder: (context) {
          final colors = Theme.of(context).colorScheme;

          return Scaffold(
            backgroundColor: colors.backgroundColor,
            body: Stack(
              children: [
                const BackgroundBubbles(),
                SafeArea(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: IntrinsicHeight(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const Spacer(flex: 3),
                                Center(
                                  child: Text(
                                    'Sign in',
                                    style: GoogleFonts.nunito(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w700,
                                      color: colors.textDefaultColor,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 28),

                                // Phone row: [flag +249 ▾] [Phone number]
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    GestureDetector(
                                      onTap: _pickCountry,
                                      child: Container(
                                        height: 52,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                        ),
                                        decoration: BoxDecoration(
                                          color: colors.inputGrey,
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              _countries.firstWhere(
                                                (c) =>
                                                    c['code'] == _countryCode,
                                                orElse: () => _countries.first,
                                              )['flag']!,
                                              style: const TextStyle(
                                                fontSize: 18,
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              _countryCode,
                                              style: GoogleFonts.nunito(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w700,
                                                color: colors.blackColor,
                                              ),
                                            ),
                                            const SizedBox(width: 2),
                                            Icon(
                                              Icons.arrow_drop_down,
                                              color: colors.blackColor,
                                              size: 20,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            height: 52,
                                            decoration: BoxDecoration(
                                              color: colors.inputGrey,
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              border: _phoneError != null
                                                  ? Border.all(
                                                      color:
                                                          SnackType.danger ==
                                                              SnackType.danger
                                                          ? const Color(
                                                              0xFFE53935,
                                                            )
                                                          : Colors.red,
                                                      width: 1.5,
                                                    )
                                                  : null,
                                            ),
                                            alignment: Alignment.centerLeft,
                                            child: TextField(
                                              controller: _phoneController,
                                              keyboardType: TextInputType.phone,
                                              textInputAction:
                                                  TextInputAction.done,
                                              maxLength: 9,
                                              inputFormatters: [
                                                FilteringTextInputFormatter
                                                    .digitsOnly,
                                              ],
                                              onChanged: (_) {
                                                if (_phoneError != null) {
                                                  setState(
                                                    () => _phoneError = null,
                                                  );
                                                }
                                              },
                                              onSubmitted: (_) => _signIn(),
                                              style: GoogleFonts.notoKufiArabic(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600,
                                                color: colors.blackColor,
                                              ),
                                              decoration: InputDecoration(
                                                hintText: '123456789',
                                                hintStyle: GoogleFonts.nunito(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w600,
                                                  color: colors.blackColor
                                                      .withValues(alpha: 0.3),
                                                ),
                                                border: InputBorder.none,
                                                isDense: true,
                                                counterText: '', // hide the "0/10" counter
                                                contentPadding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 14,
                                                    ),
                                              ),
                                            ),
                                          ),
                                          if (_phoneError != null)
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                top: 6,
                                                left: 4,
                                              ),
                                              child: Text(
                                                _phoneError!,
                                                style: GoogleFonts.nunito(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: const Color(
                                                    0xFFE53935,
                                                  ),
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),

                                // Sign in button
                                SizedBox(
                                  height: 52,
                                  child: ElevatedButton(
                                    onPressed: _isLoading ? null : _signIn,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: colors.territoryColor,
                                      foregroundColor: colors.onPrimary,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(26),
                                      ),
                                    ),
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
                                            'Sign in',
                                            style: GoogleFonts.nunito(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                            ),
                                          ),
                                  ),
                                ),
                                const SizedBox(height: 22),

                                // OR divider
                                Row(
                                  children: [
                                    Expanded(
                                      child: Divider(color: colors.borderColor),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                      ),
                                      child: Text(
                                        'OR',
                                        style: GoogleFonts.nunito(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: colors.textDefaultColor,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Divider(color: colors.borderColor),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 18),

                                // Social buttons
                                _SocialButton(
                                  label: 'Continue with Apple',
                                  leading: const Icon(
                                    Icons.apple,
                                    color: Colors.black,
                                    size: 24,
                                  ),
                                  onTap: () => _onSocial('Apple'),
                                ),
                                const SizedBox(height: 12),
                                _SocialButton(
                                  label: 'Continue with Google',
                                  leading: const _GoogleGLogo(),
                                  onTap: () => _onSocial('Google'),
                                ),
                                const SizedBox(height: 12),
                                _SocialButton(
                                  label: 'Continue with Facebook',
                                  leading: const Icon(
                                    Icons.facebook,
                                    color: Color(0xFF1877F2),
                                    size: 24,
                                  ),
                                  onTap: () => _onSocial('Facebook'),
                                ),

                                const Spacer(flex: 4),

                                // Terms footer
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: Text.rich(
                                    TextSpan(
                                      style: GoogleFonts.nunito(
                                        fontSize: 11,
                                        color: colors.textLightColor,
                                        height: 1.4,
                                      ),
                                      children: [
                                        const TextSpan(
                                          text: 'If you are creating a new account, ',
                                        ),
                                        TextSpan(
                                          text: 'Terms & Conditions',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            decoration:
                                                TextDecoration.underline,
                                            color: colors.textLightColor,
                                          ),
                                        ),
                                        const TextSpan(text: ' and '),
                                        TextSpan(
                                          text: 'Privacy Policy',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            decoration:
                                                TextDecoration.underline,
                                            color: colors.textLightColor,
                                          ),
                                        ),
                                        const TextSpan(
                                          text: ' will apply. You can also set up your communication preferences',
                                        ),
                                      ],
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _onSocial(String provider) {
    // TODO: wire up firebase_auth OAuthProvider for $provider
    showAppSnack(
      context,
      '$provider sign-in coming soon',
      type: SnackType.info,
    );
  }
}

/// Outlined pill button used for the three social sign-in options.
class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.label,
    required this.leading,
    required this.onTap,
  });

  final String label;
  final Widget leading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          side: const BorderSide(color: _LoginScreenState._borderGrey),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Align(alignment: Alignment.centerLeft, child: leading),
            Text(
              label,
              style: GoogleFonts.nunito(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: _LoginScreenState._textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tiny multi-color "G" approximation using a gradient circle + letter.
class _GoogleGLogo extends StatelessWidget {
  const _GoogleGLogo();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 24,
      height: 24,
      child: ShaderMask(
        shaderCallback: (bounds) => const SweepGradient(
          colors: [
            Color(0xFF4285F4),
            Color(0xFF34A853),
            Color(0xFFFBBC05),
            Color(0xFFEA4335),
            Color(0xFF4285F4),
          ],
        ).createShader(bounds),
        child: const Center(
          child: Text(
            'G',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
