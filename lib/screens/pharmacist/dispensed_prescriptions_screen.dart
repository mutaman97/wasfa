import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:erx/app/app_theme.dart';
import 'package:erx/screens/pharmacist/pharmacist_home_screen.dart';
import 'package:erx/screens/pharmacist/pharmacist_profile_screen.dart'; // Update paths if needed
import 'package:erx/screens/drug/drug_interactions_screen.dart'; // Update paths if needed
import 'package:erx/utils/svg_strings.dart';
import 'package:erx/widgets/pharmacist_bottom_nav_bar.dart'; // Your new Pharmacist Nav Bar
import 'package:erx/widgets/drawers/pharmacist_drawer.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class DispensedPrescriptionsScreen extends StatelessWidget {
  const DispensedPrescriptionsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final _searchController = TextEditingController();

    // For the pharmacist, we want to see prescriptions that have been dispensed.
    // Assuming you have a field like 'dispensed': true, or 'dispensedAt' timestamp.
    // If not, we just show the most recent prescriptions.
    final _dispensedStream = FirebaseFirestore.instance
        .collection("prescription")
        // .where("dispensed", isEqualTo: true) // Uncomment if you have this field
        .orderBy("dateTime", descending: true)
        .snapshots();

    return Scaffold(
      backgroundColor: colors.secondaryColor,
      drawer: const PharmacistDrawer(),
      body: Stack(
        children: [
          // Background SVG
          SvgPicture.string(
            SvgStrings.homeScreenBackground,
            width: MediaQuery.of(context).size.width,
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                // --- TOP BAR ---
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Menu Button (if you want drawer here) or Back Button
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
                      // Title
                      Text(
                        "Dispensed Log",
                        style: GoogleFonts.notoKufiArabic(
                          color: colors.textDefaultColor,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      // Profile Icon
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

                const SizedBox(height: 30),

                // --- BODY ---
                Expanded(
                  child: Stack(
                    children: [
                      // Main Content Area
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
                                  stream: _dispensedStream,
                                  builder: (context, snapshot) {
                                    if (snapshot.hasData) {
                                      final prescriptions = snapshot.data!.docs;

                                      if (prescriptions.isEmpty) {
                                        return Center(
                                          child: Text(
                                            "No dispensed prescriptions found.",
                                            style: GoogleFonts.notoKufiArabic(
                                              color: colors.textDefaultColor,
                                            ),
                                          ),
                                        );
                                      }

                                      return ListView.builder(
                                        padding: const EdgeInsets.only(
                                          top: 50, // Space for search bar
                                          bottom: 100, // Space for bottom nav
                                          left: 20,
                                          right: 20,
                                        ),
                                        itemCount: prescriptions.length,
                                        itemBuilder: (context, index) {
                                          final doc = prescriptions[index];
                                          final data = doc.data();
                                          final patientData =
                                              data['patient']
                                                  as Map<String, dynamic>? ??
                                              {};

                                          // Format Date
                                          String formattedDate = 'Unknown Date';
                                          if (data['dateTime'] != null) {
                                            formattedDate =
                                                DateFormat('MMM dd, yyyy')
                                                    .format(
                                                      (data['dateTime']
                                                              as Timestamp)
                                                          .toDate(),
                                                    );
                                          }

                                          return PrescriptionLogCard(
                                            prescriptionId: doc.id,
                                            displayId:
                                                (data['displayId']
                                                    as String?) ??
                                                'NO-ID',
                                            patientName:
                                                (patientData['name']
                                                    as String?) ??
                                                'Unknown Patient',
                                            hospitalName:
                                                (data['hospital'] as String?) ??
                                                'Unknown Hospital',
                                            date: formattedDate,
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

                      // --- SEARCH BOX ---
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
                                color: colors.territoryColor.withValues(
                                  alpha: 0.4,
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
                                    hintText: "Search history...",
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

                      // --- BOTTOM NAV BAR ---
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: PharmacistBottomNavBar(
                          currentIndex: 1, // Index 1 = History
                          onTap: (index) {
                            if (index == 0) {
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const PharmacistHomeScreen(),
                                ),
                                (route) => false,
                              );
                            } else if (index == 1) {
                              // Already on History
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

// --- PRESCRIPTION LOG CARD WIDGET ---
class PrescriptionLogCard extends StatelessWidget {
  final String prescriptionId;
  final String displayId;
  final String patientName;
  final String hospitalName;
  final String date;

  const PrescriptionLogCard({
    Key? key,
    required this.prescriptionId,
    required this.displayId,
    required this.patientName,
    required this.hospitalName,
    required this.date,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.secondaryColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Icon representing Dispensed
          CircleAvatar(
            radius: 25,
            backgroundColor: colors.territoryColor.withValues(alpha: 0.1),
            child: Icon(
              Icons.check_circle,
              color: colors.territoryColor,
              size: 30,
            ),
          ),
          const SizedBox(width: 15),

          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  patientName,
                  style: GoogleFonts.notoKufiArabic(
                    color: colors.textDefaultColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  "$hospitalName • $date",
                  style: GoogleFonts.nunito(
                    color: colors.textLightColor,
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          // Display ID Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: colors.primaryColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: colors.territoryColor.withValues(alpha: 0.3),
              ),
            ),
            child: Text(
              displayId,
              style: GoogleFonts.nunito(
                color: colors.territoryColor,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
