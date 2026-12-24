import 'dart:convert'; // Add this

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:erx/screens/assistant/assistant_home_screen.dart';
import 'package:erx/screens/auth/signup_screen.dart';
import 'package:erx/screens/auth/user_type_screen.dart';
import 'package:erx/screens/patient/patient_home_screen.dart';
import 'package:erx/screens/pharmacist/pharmacist_home_screen.dart';
import 'package:http/http.dart' as http; // Add this
import 'package:erx/screens/doctor/doctor_home_screen.dart';
import 'package:erx/utils/color_palette.dart';
import 'package:erx/widgets/background_bubbles.dart';
import 'package:erx/widgets/otp_text_field.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OtpScreen extends StatefulWidget {
  final String phoneNo;
  const OtpScreen({Key? key, required this.phoneNo}) : super(key: key);

  @override
  _OtpScreenState createState() => _OtpScreenState();
}

class _OtpScreenState() extends State<OtpScreen> {
  String otp = '';
  bool _isLoading = false;

  // Future _sendCode() async {
  //   FirebaseAuth.instance.verifyPhoneNumber(
  //     phoneNumber: "+249${widget.phoneNo}",
  //     verificationCompleted: (PhoneAuthCredential credential) async {
  //       // ANDROID ONLY!

  //       // Sign the user in (or link) with the auto-generated credential
  //       await FirebaseAuth.instance.signInWithCredential(credential).then((
  //         value,
  //       ) async {
  //         if (value.user != null) {
  //           // Force refresh token for auto-retrieval
  //           await FirebaseAuth.instance.currentUser?.getIdToken(true);
  //           if (mounted) {
  //             // Navigate forward instead of popping back
  //             Navigator.of(context).pushAndRemoveUntil(
  //               MaterialPageRoute(
  //                 builder: (context) => const DoctorHomeScreen(),
  //               ),
  //               (route) => false,
  //             );
  //             showAppSnack(context, "Login Successful!");
  //           }
  //         }
  //       });
  //     },
  //     verificationFailed: (FirebaseAuthException e) {
  //       if (e.code == 'invalid-phone-number') {
  //         showAppSnack(context, "Invalid phone number");
  //       } else {
  //         showAppSnack(context, "Verification failed: ${e.message}");
  //       }
  //     },
  //     codeSent: (String verificationId, int? resendToken) async {
  //       _vId = verificationId;
  //     },
  //     codeAutoRetrievalTimeout: (String verificationId) {
  //       // Auto-resolution timed out...
  //     },
  //   );
  // }

  // @override
  // void initState() {
  //   _sendCode();
  //   super.initState();
  // }

  // 🛑 The _sendCode() function is REMOVED.
  // The OTP was already sent by the LoginScreen calling NestJS.

  Future<void> _verifyOtpAndLogin() async {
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
            showAppSnack(context, "Login Successful!");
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
        );
      }
    } catch (e) {
      showAppSnack(context, "Error: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: ColorPalette.chineseBlack,
      body: Stack(
        children: [
          const BackgroundBubbles(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 75),
              const Expanded(child: SizedBox()),
              Padding(
                padding: const EdgeInsets.only(left: 20.0),
                child: Text(
                  "Enter OTP",
                  style: GoogleFonts.nunito(
                    fontSize: 25,
                    color: ColorPalette.honeyDew,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(15.0),
                child: OTPTextField(
                  fieldStyle: FieldStyle.box,
                  otpFieldStyle: OtpFieldStyle(
                    borderColor: ColorPalette.coolGrey,
                    enabledBorderColor: ColorPalette.coolGrey,
                    focusBorderColor: ColorPalette.malachiteGreen,
                  ),
                  fieldWidth: 45,
                  // margin: EdgeInsets.zero,
                  outlineBorderRadius: 14,
                  length: 6,
                  width: double.infinity,
                  style: GoogleFonts.nunito(
                    fontSize: 20,
                    color: ColorPalette.honeyDew,
                    fontWeight: FontWeight.bold,
                  ),
                  textFieldAlignment: MainAxisAlignment.spaceAround,
                  onCompleted: (value) {
                    otp = value;
                  },
                ),
              ),
              const Expanded(child: SizedBox()),
              Center(
                child: MaterialButton(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(50),
                  ),
                  color: ColorPalette.malachiteGreen,
                  onPressed: _isLoading
                      ? null
                      // : () async {
                      //     if (otp.length == 6) {
                      //       setState(() => _isLoading = true);
                      //       try {
                      //         final PhoneAuthCredential credential =
                      //             PhoneAuthProvider.credential(
                      //               verificationId: _vId,
                      //               smsCode: otp,
                      //             );
                      //         final userCredential = await FirebaseAuth.instance
                      //             .signInWithCredential(credential);
                      //         if (userCredential.user != null) {
                      //           Navigator.of(context).pop();
                      //           showAppSnack(context, "Login Successful!");
                      //         }
                      //       } on FirebaseAuthException catch (e) {
                      //         // 3. Handle errors properly
                      //         showAppSnack(context, "Error: ${e.message}");
                      //       } catch (e) {
                      //         showAppSnack(context, "An unexpected error occurred");
                      //       } finally {
                      //         // 4. Stop loading even if error occurs
                      //         if (mounted) {
                      //           setState(() => _isLoading = false);
                      //         }
                      //       }
                      //     } else {
                      //       showAppSnack(context, "Please enter the 6-digit OTP");
                      //     }
                      //   },
                      : () {
                          if (otp.length == 6) {
                            _verifyOtpAndLogin(); // 👈 Call the new function
                          } else {
                            showAppSnack(
                              context,
                              "Please enter the 6-digit OTP",
                            );
                          }
                        },

                  child: _isLoading
                      ? const SizedBox(
                          height: 25,
                          width: 25,
                          child: CircularProgressIndicator(
                            color: ColorPalette.chineseBlack,
                            strokeWidth: 2.5,
                          ),
                        )
                      : Text(
                          "Next",
                          style: GoogleFonts.nunito(
                            fontSize: 25,
                            color: ColorPalette.chineseBlack,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 75),
            ],
          ),
        ],
      ),
    );
  }
}
