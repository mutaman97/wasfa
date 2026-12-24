import 'package:erx/app/app_theme.dart';
import 'package:erx/data/cubits/system/app_theme_cubit.dart';
import 'package:erx/providers/locale_provider.dart';
import 'package:erx/screens/doctor/doctor_profile_screen.dart';
import 'package:erx/utils/color_palette.dart';
import 'package:erx/utils/snackbar.dart';
import 'package:erx/utils/svg_strings.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class const DoctorDrawer({Key? key}) extends StatelessWidget {
  this : super(key: key);

  void _showLanguageBottomSheet(BuildContext context) {
    // 1. Capture the provider BEFORE opening the bottom sheet
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final colors = Theme.of(context).colorScheme;

    showModalBottomSheet(
      context: context,
      // backgroundColor: colors.backgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext bottomSheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Select Language",
                  style: GoogleFonts.nunito(
                    color: colors.textDefaultColor,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),

                // ENGLISH OPTION (UK Flag)
                ListTile(
                  leading: const Text(
                    "🇬🇧", // UK Flag Emoji
                    style: TextStyle(fontSize: 20),
                  ),
                  title: Text(
                    "English",
                    style: GoogleFonts.notoKufiArabic(
                      color: colors.textDefaultColor,
                    ),
                  ),
                  trailing: Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: colors.textDefaultColor,
                  ),
                  onTap: () {
                    localeProvider.setLocale(const Locale('en'));
                    Navigator.pop(bottomSheetContext);
                  },
                ),

                // ARABIC OPTION (Sudan Flag)
                ListTile(
                  leading: const Text(
                    "🇸🇩", // Sudan Flag Emoji
                    style: TextStyle(fontSize: 20),
                  ),
                  title: Text(
                    "العربية (Arabic)",
                    style: GoogleFonts.notoKufiArabic(
                      color: colors.textDefaultColor,
                    ),
                  ),
                  trailing: Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: colors.textDefaultColor,
                  ),
                  onTap: () {
                    localeProvider.setLocale(const Locale('ar'));
                    Navigator.pop(bottomSheetContext);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDarkMode = context.watch<AppThemeCubit>().isDarkMode();

    return Drawer(
      elevation: 20,
      shadowColor: ColorPalette.malachiteGreen,
      backgroundColor: colors.backgroundColor,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Header Section
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
                colors: [colors.backgroundColor, colors.territoryColor],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Adding the Logo to match home screen
                Row(
                  children: [
                    // Assuming you have the logo string, if not you can remove this Row
                    // SvgPicture.string(SvgStrings.logoE, height: 24, color: ColorPalette.honeyDew),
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
                    const SizedBox(width: 8),
                    Text(
                      "wasfa",
                      style: GoogleFonts.nunito(
                        color: colors.textColorDark,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  "Doctor Menu",
                  style: GoogleFonts.nunito(
                    color: colors.textDefaultColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          // Menu Items
          // _buildDrawerItem(
          //   context: context,
          //   icon: Icons.home_outlined,
          //   title: 'Home',
          //   onTap: () => Navigator.pop(context),
          // ),
          // _buildDrawerItem(
          //   context: context,
          //   icon: Icons.history,
          //   title: 'Prescription History',
          //   onTap: () {
          //     Navigator.pop(context);
          //     // Add navigation logic here
          //   },
          // ),
          _buildDrawerItem(
            context: context,
            icon: Icons.person_outline,
            title: 'My Profile',
            onTap: () {
              Navigator.pop(context); // Closes the drawer
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const DoctorProfileScreen(),
                ),
              );
            },
          ),
          _buildDrawerItem(
            context: context,
            icon: Icons.settings_outlined,
            title: 'Settings',
            onTap: () {
              Navigator.pop(context);
              // Add navigation logic here
            },
          ),

          // --- DARK MODE TOGGLE (Moved Here) ---
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 4,
            ),
            secondary: Icon(
              isDarkMode ? Icons.dark_mode : Icons.light_mode,
              color: colors.textDefaultColor,
            ),
            title: Text(
              "Dark Mode",
              style: GoogleFonts.nunito(
                color: colors.textDefaultColor,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            value: isDarkMode,
            activeColor: colors.territoryColor,
            onChanged: (value) {
              context.read<AppThemeCubit>().toggleTheme();
            },
          ),

          // LANGUAGE BUTTON ADDED HERE
          _buildDrawerItem(
            context: context,
            icon: Icons.language,
            title: 'Language',
            onTap: () {
              Navigator.pop(context); // Close the drawer first
              _showLanguageBottomSheet(context); // Open the bottom sheet
            },
          ),

          const Divider(
            color: ColorPalette.charlestonGreen,
            thickness: 1,
            height: 32,
          ),

          _buildDrawerItem(
            context: context,
            icon: Icons.logout,
            title: 'Logout',
            textColor: Colors.redAccent, // Make logout distinct
            iconColor: Colors.redAccent,
            onTap: () async {
              await FirebaseAuth.instance.signOut();
              if (!context.mounted) return;
              Navigator.of(context).popUntil((route) => route.isFirst);
              // showAppSnack(context, "Logout Success!", type: SnackType.success);
            },
            // onTap: () {
            //   Provider.of<SharedPreferences>(
            //     context,
            //     listen: false,
            //   ).remove("userType");
            //   FirebaseAuth.instance.signOut().then((value) {
            //     showAppSnack(context,"Logout Success!");
            //   });
            // },

            // onTap: () async {
            //   // 1. Close the drawer first so the UI is not watching data
            //   Navigator.of(context).pop();

            //   // 2. Get SharedPreferences directly (no Provider needed)
            //   final prefs = await SharedPreferences.getInstance();
            //   await prefs.remove("userType");

            //   // 3. Sign out
            //   await FirebaseAuth.instance.signOut();

            //   // 4. Toast (guard with mounted if this widget may be disposed)
            //   if (context.mounted) {
            //     showAppSnack(context,"Logout Success!");
            //   }

            //   // 5. Note: The AuthHandler will automatically route the user
            //   // back to the LoginScreen because it listens to authStateChanges.
            // },
          ),
        ],
      ),
    );
  }

  // Helper method to create consistent styled menu items
  Widget _buildDrawerItem({
    required BuildContext context, // <-- Add this
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? textColor,
    Color? iconColor,
  }) {
    final colors = Theme.of(context).colorScheme;

    return ListTile(
      leading: Icon(icon, color: iconColor ?? colors.textDefaultColor),
      title: Text(
        title,
        style: GoogleFonts.nunito(
          color: textColor ?? colors.textDefaultColor,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
    );
  }
}
