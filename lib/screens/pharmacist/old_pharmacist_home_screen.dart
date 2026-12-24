import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:erx/app/app_localization.dart';
import 'package:erx/app/app_theme.dart';
import 'package:erx/screens/prescription_screen.dart';
import 'package:erx/utils/color_palette.dart';
import 'package:erx/utils/snackbar.dart';
import 'package:erx/utils/svg_strings.dart';
import 'package:erx/widgets/otp_text_field.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:erx/widgets/drawers/pharmacist_drawer.dart';

class PharmacistHomeScreen extends StatelessWidget {
  PharmacistHomeScreen({Key? key}) : super(key: key);
  final _nameStream = FirebaseFirestore.instance
      .collection("pharmacist")
      .doc(FirebaseAuth.instance.currentUser!.phoneNumber)
      .snapshots();

  final _searchController = TextEditingController();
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
                // Top Extra padding
                const SizedBox(height: 20),
                // Top logo/menu/profile
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // menu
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
                      // logo
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox(height: 5),
                              Transform.rotate(
                                angle: 8 * 22 / 7 / 180,
                                child: SvgPicture.string(
                                  SvgStrings.logoE,
                                  height: 38,
                                ),
                              ),
                            ],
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
                      // Profile
                      GestureDetector(
                        onTap: () {
                          Provider.of<SharedPreferences>(
                            context,
                            listen: false,
                          ).remove("userType");
                          FirebaseAuth.instance.signOut().then((value) {
                            showAppSnack(
                              context,
                              "Logout Success!",
                              type: SnackType.success,
                            );
                            Navigator.of(context).pop();
                          });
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
                // Greatings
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
                    } else {
                      return Padding(
                        padding: const EdgeInsetsDirectional.only(
                          top: 30,
                          start: 25,
                        ),
                        child: Text(
                          "Hello !",
                          style: GoogleFonts.notoKufiArabic(
                            color: colors.textDefaultColor,
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      );
                    }
                  },
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: 5, start: 25),
                  child: Text(
                    AppLocalization.of(context)!
                            .getTranslatedValues('great_day') ??
                        "Hope you have a great day!",
                    style: GoogleFonts.notoKufiArabic(
                      color: colors.textDefaultColor,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                // Body
                Expanded(
                  child: Stack(
                    children: [
                      // Main content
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
                                Text(
                                  "Enter Prescription ID",
                                  style: GoogleFonts.nunito(
                                    color: colors.textDefaultColor,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 30),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  child: KeyedSubtree(
                                    // Force rebuild when theme changes
                                    key: ValueKey(Theme.of(context).brightness),
                                    child: OTPTextField(
                                      length: 8,
                                      fieldStyle: FieldStyle.box,
                                      otpFieldStyle: OtpFieldStyle(
                                        borderColor: colors.borderColor,
                                        enabledBorderColor: colors.borderColor,
                                        focusBorderColor: colors.territoryColor,
                                      ),
                                      fieldWidth: 45,
                                      outlineBorderRadius: 14,
                                      width: double.infinity,
                                      style: GoogleFonts.nunito(
                                        fontSize: 20,
                                        color: colors.textDefaultColor, // This will now update correctly
                                        fontWeight: FontWeight.bold,
                                      ),
                                      textFieldAlignment:
                                          MainAxisAlignment.spaceAround,
                                      onCompleted: (value) {},
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 120),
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
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const PrescriptionScreen(
                                                prescriptionId: "1234",
                                                displayId: "LBF0ATC3",
                                                hospitalName: "ABC hosp",
                                                doctorName: "xyz def",
                                                hospitalAddress:
                                                    "Lane 1, lane 2, pincode",
                                                prescriptionDate: "25-03-2022",
                                                patientName: "Xyz Abc",
                                                diagnosis: "X test",
                                                knownHistory:
                                                    "Diabetes, headache",
                                                patientAge: 25,
                                                patientBp: "120/80",
                                                patientHeight: "5.5",
                                                patientTemp: 37,
                                                patientWeight: 76,
                                              ),
                                        ),
                                      );
                                    },
                                    child: Text(
                                      "Retrieve",
                                      style: GoogleFonts.nunito(
                                        fontSize: 25,
                                        color: ColorPalette.chineseBlack,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Search  box
                      Padding(
                        padding: const EdgeInsets.only(left: 40, right: 40),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          height: 60,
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
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SvgPicture.string(
                                SvgStrings.search,
                                colorFilter: ColorFilter.mode(
                                  colors.textLightColor,
                                  BlendMode.srcIn,
                                ),
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: TextField(
                                  textInputAction: TextInputAction.done,
                                  controller: _searchController,
                                  keyboardType: TextInputType.text,
                                  decoration: InputDecoration(
                                    enabledBorder: InputBorder.none,
                                    border: InputBorder.none,
                                    hintText:
                                        AppLocalization.of(context)!
                                            .getTranslatedValues(
                                              'search_prescription',
                                            ) ??
                                        'Search for prescription',
                                    hintStyle: GoogleFonts.notoKufiArabic(
                                      fontSize: 16,
                                      color: colors.textLightColor,
                                    ),
                                  ),
                                  style: GoogleFonts.notoKufiArabic(
                                    fontSize: 16,
                                    color: colors.textDefaultColor,
                                  ),
                                  cursorColor: colors.territoryColor,
                                ),
                              ),
                            ],
                          ),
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
