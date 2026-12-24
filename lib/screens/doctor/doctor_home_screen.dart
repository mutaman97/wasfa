import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:erx/app/app_localization.dart';
import 'package:erx/app/app_theme.dart';
import 'package:erx/screens/doctor/doctor_patients_screen.dart';
import 'package:erx/screens/doctor/doctor_profile_screen.dart';
import 'package:erx/screens/doctor/new_prescription_screen.dart';
import 'package:erx/screens/drug/drug_interactions_screen.dart';
import 'package:erx/utils/svg_strings.dart';
import 'package:erx/widgets/doctor_bottom_nav_bar.dart';
import 'package:erx/widgets/drawers/doctor_drawer.dart';
import 'package:erx/widgets/prescription_card.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class DoctorHomeScreen extends StatelessWidget {
  const DoctorHomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final _nameStream = FirebaseFirestore.instance
        .collection("doctor")
        .doc(FirebaseAuth.instance.currentUser!.phoneNumber)
        .snapshots();
    final _prescriptionStream = FirebaseFirestore.instance
        .collection("prescription")
        .where(
          "doctorID",
          isEqualTo: FirebaseAuth.instance.currentUser!.phoneNumber,
        )
        .orderBy('dateTime', descending: true)
        .snapshots(includeMetadataChanges: true);
    final _searchController = TextEditingController();

    final f = DateFormat('yyyy-MM-dd');

    return Scaffold(
      backgroundColor: colors.secondaryColor,
      drawer: const DoctorDrawer(),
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
                                  // colorFilter: ColorFilter.mode(
                                  //   colors.textDefaultColor,
                                  //   BlendMode.srcIn,
                                  // ),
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
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const DoctorProfileScreen(),
                            ),
                          );
                        },
                        child: SizedBox(
                          height: 40,
                          width: 40,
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
                    // 1. Resolve the display name safely
                    String displayName;
                    if (snapshot.hasData &&
                        snapshot.data!.exists &&
                        snapshot.data!.data() != null) {
                      final data = snapshot.data!.data()!;
                      final rawName = data['name'];
                      if (rawName is String && rawName.trim().isNotEmpty) {
                        displayName = rawName.trim().split(' ').first;
                      } else {
                        displayName = ''; // doc exists but no name yet
                      }
                    } else {
                      displayName = ''; // still loading, error, or doc missing
                    }

                    final greetingKey = displayName.isEmpty
                        ? 'hello'
                        : 'hello_dr';
                    final greetingFallback = displayName.isEmpty
                        ? 'Hello!'
                        : 'Hello Dr';
                    final translated =
                        AppLocalization.of(context)!
                            .getTranslatedValues(greetingKey) ??
                        greetingFallback;

                    final text = displayName.isEmpty
                        ? translated
                        : '$translated $displayName!';

                    return Padding(
                      padding: const EdgeInsetsDirectional.only(
                        top: 30,
                        start: 25,
                      ),
                      child: Text(
                        text,
                        style: GoogleFonts.notoKufiArabic(
                          color: colors.textDefaultColor,
                          fontSize: 23,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    );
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
                            child:
                                StreamBuilder<
                                  QuerySnapshot<Map<String, dynamic>>
                                >(
                                  stream: _prescriptionStream,
                                  builder:
                                      (
                                        context,
                                        AsyncSnapshot<
                                          QuerySnapshot<Map<String, dynamic>>
                                        >
                                        snapshot,
                                      ) {
                                        if (snapshot.hasData) {
                                          return ListView.builder(
                                            padding: const EdgeInsets.only(
                                              top: 1,
                                              bottom: 80,
                                            ),
                                            itemCount:
                                                snapshot.data!.docs.length + 1,
                                            itemBuilder: (context, index) {
                                              if (index == 0) {
                                                return const SizedBox(
                                                  height: 50,
                                                );
                                              }

                                              // Define the document data once to keep the code clean
                                              final doc = snapshot
                                                  .data!
                                                  .docs[index - 1];
                                              final data = doc.data();

                                              // Determine if there are pending local writes
                                              final bool isPendingSync =
                                                  doc.metadata.hasPendingWrites;

                                              // Safely retrieve dateTime
                                              final rawDateTime =
                                                  data['dateTime'];
                                              String prescriptionDate;

                                              if (rawDateTime is Timestamp) {
                                                prescriptionDate = f.format(
                                                  rawDateTime.toDate(),
                                                );
                                              } else if (isPendingSync) {
                                                prescriptionDate = 'Pending sync'; // Or use your localized text
                                              } else {
                                                prescriptionDate =
                                                    ''; // Or 'N/A'
                                              }

                                              final patientData =
                                                  data['patient']
                                                      as Map<
                                                        String,
                                                        dynamic
                                                      >? ??
                                                  {};
                                              final generalInfo =
                                                  patientData['generalInfo']
                                                      as Map<
                                                        String,
                                                        dynamic
                                                      >? ??
                                                  {};

                                              return PrescriptionCard(
                                                prescriptionId: doc.id,
                                                displayId:
                                                    data['displayId']
                                                        as String? ??
                                                    'NULL',
                                                hospitalName:
                                                    data['hospital']
                                                        as String? ??
                                                    'Unknown Hospital',
                                                prescriptionDate:
                                                    prescriptionDate,
                                                followUpDate:
                                                    data['followUp'] as String?,
                                                patientName:
                                                    patientData['name']
                                                        as String? ??
                                                    'Unknown Patient',

                                                // Newly added parameters based on your Firestore document:
                                                doctorName:
                                                    data['doctorName']
                                                        as String?,
                                                diagnosis:
                                                    data['diagnosis']
                                                        as String?,
                                                knownHistory:
                                                    data['knownHistory']
                                                        as String?,

                                                // Extract from nested maps and convert to strings
                                                patientAge: int.tryParse(
                                                  patientData['age']
                                                          ?.toString() ??
                                                      '',
                                                ),

                                                patientWeight: int.tryParse(
                                                  generalInfo['weight']
                                                          ?.toString() ??
                                                      '',
                                                ),
                                                patientBp: generalInfo['bp']
                                                    ?.toString(),
                                                patientTemp: int.tryParse(
                                                  generalInfo['temperature']
                                                          ?.toString() ??
                                                      '',
                                                ),
                                              );
                                            },
                                          );
                                        } else {
                                          return Center(
                                            child: SizedBox(
                                              height: 35,
                                              width: 35,
                                              child: CircularProgressIndicator(
                                                color: colors.territoryColor,
                                              ),
                                            ),
                                          );
                                        }
                                      },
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
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: DoctorBottomNavBar(
                          currentIndex: 0, // We are on the Home screen
                          onTap: (index) {
                            if (index == 0) {
                              // Already on Home, do nothing
                            } else if (index == 1) {
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const DoctorPatientsScreen(),
                                ),
                              );
                            } else if (index == 2) {
                              Navigator.of(context, rootNavigator: true).push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const DrugInteractionsScreen(
                                        userType: "doctor",
                                      ),
                                ),
                              );
                            } else if (index == 3) {
                              Navigator.of(context, rootNavigator: true).push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const DoctorProfileScreen(),
                                ),
                              );
                            }
                          },
                        ),
                      ),
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 30),
                          child: FloatingActionButton(
                            heroTag: "prescription_fab",
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) {
                                    return const NewPrescriptionScreen();
                                  },
                                ),
                              );
                            },
                            backgroundColor: colors.territoryColor,
                            shape: const CircleBorder(),
                            child: const Icon(Icons.add, color: Colors.white),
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
