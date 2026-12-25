import 'dart:async';
import 'dart:convert';

import 'package:erx/app/app_localization.dart';
import 'package:erx/app/app_theme.dart';
import 'package:erx/utils/snackbar.dart';
import 'package:erx/widgets/background_bubbles.dart';
import 'package:erx/widgets/otp_text_field.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

class OtpScreen extends StatefulWidget {
  final String phoneNo;
  const OtpScreen({Key? key, required this.phoneNo}) : super(key: key);

  @override
  _OtpScreenState createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  static const int _otpLength = 4; // match the 4-box mockup
  static const int _resendCooldown = 60;

  // Mockup palette (white/green)
  static const Color _green = Color(0xFF2BB673);
  static const Color _boxBg = Color(0xFFE9F7F0);

  String otp = '';
  bool _isLoading = false;
  bool _isResending = false;

  Timer? _timer;
  int _secondsLeft = _resendCooldown;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startResendTimer() {
    _timer?.cancel();
    setState(() {
      _secondsLeft = _resendCooldown;
      _canResend = false;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {
        if (_secondsLeft > 0) {
          _secondsLeft--;
        } else {
          _canResend = true;
          t.cancel();
        }
      });
    });
  }

  Future<void> _resendCode(BuildContext context) async {
    if (!_canResend || _isResending) return;
    setState(() => _isResending = true);

    try {
      final response = await http.post(
        Uri.parse('https://wasfa.ozone-ac.com/auth/send-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phone': widget.phoneNo}),
      );

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 201) {
        _startResendTimer();
        setState(() => otp = '');
        showAppSnack(context, "Code resent", type: SnackType.success);
      } else {
        showAppSnack(context, "Failed to resend code", type: SnackType.warning);
      }
    } catch (e) {
      showAppSnack(context, "Error: $e", type: SnackType.danger);
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  Future<void> _verifyOtpAndLogin(BuildContext context) async {
    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse('https://wasfa.ozone-ac.com/auth/verify-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phone': widget.phoneNo, 'otp': otp}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> data =
            jsonDecode(response.body) as Map<String, dynamic>;

        final String customToken = data['customToken'].toString();

        final userCredential = await FirebaseAuth.instance
            .signInWithCustomToken(customToken);

        if (userCredential.user != null) {
          if (mounted) {
            showAppSnack(context, "Login Successful!", type: SnackType.success);
            // AuthHandler listens to authStateChanges and will swap the tree
            // to RoleRouter → routes to the correct screen based on the role
            // claim (or UserTypeScreen if no claim yet).
            Navigator.of(context).popUntil((route) => route.isFirst);
          }
        }
      } else {
        final Map<String, dynamic> errorData =
            jsonDecode(response.body) as Map<String, dynamic>;
        showAppSnack(
          context,
          errorData['message']?.toString() ?? "Invalid OTP",
          type: SnackType.warning,
        );
      }
    } catch (e) {
      showAppSnack(context, "Error: $e", type: SnackType.danger);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _submit(BuildContext context) {
    if (otp.length == _otpLength) {
      _verifyOtpAndLogin(context);
    } else {
      showAppSnack(context, "Please enter the $_otpLength-digit OTP");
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
            resizeToAvoidBottomInset: true,
            backgroundColor: colors.backgroundColor,
            body: Stack(
              children: [
                const BackgroundBubbles(),
                SafeArea(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final media = MediaQuery.of(context);
                      final keyboardInset = media.viewInsets.bottom;

                      // The LayoutBuilder gives us the exact available height of the
                      // visible viewport (already accounting for the keyboard because
                      // Scaffold resizes with resizeToAvoidBottomInset: true).
                      // We subtract our own scroll padding so the ConstrainedBox's
                      // minHeight matches the *visible* content area exactly.
                      const double topPad = 80;
                      const double bottomPad = 24;
                      final double minContentHeight =
                          (constraints.maxHeight - topPad - bottomPad).clamp(
                            0.0,
                            double.infinity,
                          );

                      return SingleChildScrollView(
                        padding: EdgeInsets.only(
                          left: 24,
                          right: 24,
                          top: topPad,
                          bottom: keyboardInset + bottomPad,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: minContentHeight,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Title
                              Center(
                                child: Text(
                                  "Enter verification code",
                                  style: GoogleFonts.notoKufiArabic(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: colors.textDefaultColor,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 18),

                              // Subtitle with phone number
                              Text(
                                "Please verify your account by entering the code sent to ${widget.phoneNo}",
                                style: GoogleFonts.notoKufiArabic(
                                  fontSize: 14,
                                  color: colors.textLightColor,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 28),

                              // OTP boxes
                              OTPTextField(
                                fieldStyle: FieldStyle.box,
                                otpFieldStyle: OtpFieldStyle(
                                  backgroundColor: colors.inputGrey,
                                  borderColor: colors.borderColor,
                                  enabledBorderColor: colors.borderColor,
                                  focusBorderColor: colors.territoryColor,
                                ),
                                fieldWidth: 50,
                                outlineBorderRadius: 12,
                                length: _otpLength,
                                width: double.infinity,
                                style: GoogleFonts.nunito(
                                  fontSize: 18,
                                  color: colors.blackColor,
                                  fontWeight: FontWeight.w700,
                                ),
                                textFieldAlignment: MainAxisAlignment.center,
                                onChanged: (value) => otp = value,
                                onCompleted: (value) {
                                  otp = value;
                                  _submit(context);
                                },
                              ),
                              const SizedBox(height: 26),

                              // Resend row
                              Center(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      "Did not receive code? ",
                                      style: GoogleFonts.nunito(
                                        fontSize: 13,
                                        color: colors.textLightColor,
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: _canResend && !_isResending
                                          ? () => _resendCode(context)
                                          : null,
                                      child: _isResending
                                          ? SizedBox(
                                              height: 14,
                                              width: 14,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: colors.territoryColor,
                                              ),
                                            )
                                          : Text(
                                              _canResend
                                                  ? "Resend"
                                                  : "Resend in ${_secondsLeft}s",
                                              style: GoogleFonts.notoKufiArabic(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w700,
                                                color: _canResend
                                                    ? _green
                                                    : colors.textLightColor
                                                          .withValues(
                                                            alpha: 0.4,
                                                          ),
                                                decoration: _canResend
                                                    ? TextDecoration.underline
                                                    : TextDecoration.none,
                                              ),
                                            ),
                                    ),
                                  ],
                                ),
                              ),

                              // Spacer absorbs leftover vertical space and pushes the
                              // button to the bottom when there's room. It collapses to
                              // 0 when the keyboard shrinks the available height.
                              const SizedBox(height: 44),

                              // Next button
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: colors.territoryColor,
                                    foregroundColor: colors.onPrimary,
                                    elevation: 0,
                                    minimumSize: const Size(
                                      double.infinity,
                                      52,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(26),
                                    ),
                                  ),
                                  onPressed: _isLoading
                                      ? null
                                      : () => _submit(context),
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
                                          "Next",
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
        },
      ),
    );
  }
}
