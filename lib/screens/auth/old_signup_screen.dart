import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:erx/app/app_theme.dart';
import 'package:erx/screens/doctor/doctor_qualifications_screen.dart';
import 'package:erx/screens/pharmacy_details_screen.dart';
import 'package:erx/utils/color_palette.dart';
import 'package:erx/widgets/background_bubbles.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SignupScreen extends StatelessWidget {
  final String phoneNo;

  SignupScreen({Key? key, required this.phoneNo}) : super(key: key);

  final TextEditingController _nameController = TextEditingController();

  Future<void> _onNextPressed(BuildContext context) async {
    // 1. Read role from the ID token's custom claim — no SharedPreferences
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final idTokenResult = await user.getIdTokenResult(false);
    final String? userType = idTokenResult.claims?['role'] as String?;

    if (userType == null || userType.isEmpty) {
      // No role claim — shouldn't happen here, but guard anyway
      return;
    }

    // 2. Write the base profile (name + phone) with merge
    await FirebaseFirestore.instance.collection(userType).doc(phoneNo).set({
      'name': _nameController.text,
      'phoneNo': phoneNo,
    }, SetOptions(merge: true));

    if (!context.mounted) return;

    // 3. Navigate based on role
    if (userType == 'doctor') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => DoctorQualificationScreen(
            name: _nameController.text,
            phoneNo: phoneNo,
          ),
        ),
      );
    } else if (userType == 'pharmacist') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PharmacyDetailsScreen(name: _nameController.text),
        ),
      );
    }
    // patient / assistant: RoleRouter rebuilds from the Firestore stream
    // and routes to home automatically — no explicit navigation needed.
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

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
                  "Tell us your name",
                  style: GoogleFonts.notoKufiArabic(
                    fontSize: 25,
                    color: colors.textDefaultColor,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Container(
                  alignment: Alignment.center,
                  height: 60,
                  //TODO: Do Validation
                  child: TextField(
                    textInputAction: TextInputAction.done,
                    controller: _nameController,
                    keyboardType: TextInputType.name,
                    decoration: const InputDecoration(
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(
                          color: ColorPalette.honeyDew,
                          width: 2,
                        ),
                      ),
                    ),
                    style: GoogleFonts.nunito(
                      fontSize: 20,
                      color: colors.textDefaultColor,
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
                  color: colors.territoryColor,
                  onPressed: () => _onNextPressed(context),
                  child: Text(
                    "Next",
                    style: GoogleFonts.notoKufiArabic(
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
