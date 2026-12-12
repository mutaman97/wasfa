import 'dart:convert';

import 'package:erx/utils/color_palette.dart';
import 'package:erx/utils/svg_strings.dart';
import 'package:erx/utils/toast.dart';
import 'package:erx/widgets/background_bubbles.dart';
import 'package:erx/widgets/user_type_tile.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserTypeScreen extends StatefulWidget {
  const UserTypeScreen({
    Key? key,
    required this.onComplete,
    required this.phoneNo,
  }) : super(key: key);

  final VoidCallback onComplete;
  final String phoneNo;

  @override
  State<UserTypeScreen> createState() => _UserTypeScreenState();
}

class _UserTypeScreenState extends State<UserTypeScreen> {
  int _userType = 2;
  bool _isSaving = false;

  final List<String> _userTypes = [
    'patient',
    'pharmacist',
    'doctor',
    'assistant',
  ];

  Future<void> _saveRoleAndContinue() async {
    setState(() => _isSaving = true);

    final selectedRole = _userTypes[_userType];

    try {
      // 1. Get a fresh ID token to authenticate the set-role call
      final idToken = await FirebaseAuth.instance.currentUser?.getIdToken();
      if (idToken == null) {
        showTextToast("Session expired, please log in again");
        return;
      }

      // 2. Ask the backend to set the `role` custom claim
      final response = await http.post(
        Uri.parse('https://wasfa.ozone-ac.com/auth/set-role'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $idToken',
        },
        body: jsonEncode({'phone': widget.phoneNo, 'role': selectedRole}),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        final Map<String, dynamic> errorData =
            jsonDecode(response.body) as Map<String, dynamic>;
        showTextToast(errorData['message']?.toString() ?? "Failed to set role");
        return;
      }

      // 3. Force a token refresh so the new `role` claim is available
      await FirebaseAuth.instance.currentUser?.getIdToken(true);

      // 4. Cache locally for screens that read it synchronously
      await Provider.of<SharedPreferences>(
        context,
        listen: false,
      ).setString("userType", selectedRole);

      // 5. Continue to the next step
      widget.onComplete();
    } catch (e) {
      showTextToast("Error: $e");
    } finally {
      if (mounted) setState(() => _isSaving = false);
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
          Center(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 75),
                const Expanded(child: SizedBox()),
                Center(
                  child: Text(
                    "You are a",
                    style: GoogleFonts.nunito(
                      fontSize: 28,
                      color: ColorPalette.honeyDew,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    GestureDetector(
                      child: UserTypeTile(
                        svgString: SvgStrings.patient,
                        userType: "Patient",
                        isSelected: _userType == 0,
                      ),
                      onTap: () {
                        setState(() {
                          _userType = 0;
                        });
                      },
                    ),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _userType = 1;
                        });
                      },
                      child: UserTypeTile(
                        svgString: SvgStrings.pharmacist,
                        userType: "Pharmacist",
                        isSelected: _userType == 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _userType = 2;
                        });
                      },
                      child: UserTypeTile(
                        svgString: SvgStrings.doctor,
                        userType: "Doctor",
                        isSelected: _userType == 2,
                      ),
                    ),
                    // GestureDetector(
                    //   onTap: () {
                    //     setState(() {
                    //       _userType = 3;
                    //     });
                    //   },
                    //   child: UserTypeTile(
                    //     svgString: SvgStrings.assistant,
                    //     userType: "Assistant",
                    //     isSelected: _userType == 3,
                    //   ),
                    // ),
                  ],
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
                    onPressed: _isSaving ? null : _saveRoleAndContinue,
                    child: _isSaving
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
          ),
        ],
      ),
    );
  }
}
