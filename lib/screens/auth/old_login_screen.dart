import 'dart:convert';

import 'package:erx/screens/auth/otp_screen.dart';
import 'package:erx/app/app_theme.dart';
import 'package:erx/utils/color_palette.dart';
import 'package:erx/widgets/background_bubbles.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http; // Add this

class LoginScreen extends StatelessWidget {
  LoginScreen({Key? key}) : super(key: key);
  final TextEditingController _phoneNoController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: colors.backgroundColor,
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
                  "Enter your phone number",
                  style: GoogleFonts.notoKufiArabic(
                    fontSize: 25,
                    color: colors.textDefaultColor,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(15.0),
                child: Container(
                  alignment: Alignment.center,
                  height: 60,
                  // Remove the BoxDecoration border from here
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: TextField(
                    textInputAction: TextInputAction.done,
                    controller: _phoneNoController,
                    keyboardType: TextInputType.phone,
                    style: GoogleFonts.notoKufiArabic(
                      fontSize: 20,
                      color: colors.textDefaultColor,
                    ),
                    decoration: InputDecoration(
                      // 1. Define the border here instead
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: colors.textDefaultColor,
                          width: 2,
                        ),
                      ),
                      // 2. Define the focused border
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: colors.territoryColor,
                          width: 2,
                        ),
                      ),
                      hintText: "5434567890",
                      hintStyle: GoogleFonts.nunito(
                        fontSize: 20,
                        color: colors.textDefaultColor.withValues(alpha: 0.7),
                      ),
                      prefixIcon: Padding(
                        padding: const EdgeInsets.only(left: 15.0, right: 5.0),
                        child: Text(
                          "+249",
                          style: GoogleFonts.nunito(
                            fontSize: 20,
                            color: colors.territoryColor,
                          ),
                        ),
                      ),
                      prefixIconConstraints: const BoxConstraints(
                        minWidth: 0,
                        minHeight: 0,
                      ),
                      filled: true,
                      fillColor: Colors.transparent,
                    ),
                    cursorColor: colors.territoryColor,
                  ),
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
                  // onPressed: () {
                  //   Navigator.of(context).push(
                  //     MaterialPageRoute(
                  //       builder: (context) {
                  //         return OtpScreen(phoneNo: _phoneNoController.text);
                  //       },
                  //     ),
                  //   );
                  // },
                  onPressed: () async {
                    final phone = "+249${_phoneNoController.text}";

                    // 1. Show a loading indicator (optional but recommended)
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (context) =>
                          const Center(child: CircularProgressIndicator()),
                    );

                    try {
                      // 2. Call your NestJS backend
                      final response = await http.post(
                        Uri.parse('https://wasfa.ozone-ac.com/auth/send-otp'),
                        headers: {'Content-Type': 'application/json'},
                        body: jsonEncode({'phone': phone}),
                      );

                      Navigator.of(context).pop(); // Close loading dialog

                      if (response.statusCode == 200 ||
                          response.statusCode == 201) {
                        // 3. Success! Navigate to OTP screen
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => OtpScreen(
                              phoneNo: phone,
                            ), // Pass full phone number
                          ),
                        );
                      } else {
                        // Handle error (e.g., Redis down, BarqSMS down)
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Failed to send OTP. Try again."),
                          ),
                        );
                      }
                    } catch (e) {
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Network error occurred."),
                        ),
                      );
                    }
                  },
                  child: Text(
                    "Next",
                    style: GoogleFonts.nunito(
                      fontSize: 25,
                      color: colors.onPrimary,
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
