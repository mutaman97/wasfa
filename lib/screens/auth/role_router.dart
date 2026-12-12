import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:erx/screens/assistant/assistant_home_screen.dart';
import 'package:erx/screens/auth/signup_screen.dart';
import 'package:erx/screens/auth/user_type_screen.dart';
import 'package:erx/screens/doctor/doctor_home_screen.dart';
import 'package:erx/screens/patient/patient_home_screen.dart';
import 'package:erx/screens/pharmacist/pharmacist_home_screen.dart';
import 'package:erx/widgets/customer_loader.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Single entry point for "where does this signed-in user go?"
/// Role comes exclusively from the Custom Claim in the ID token.
class RoleRouter extends StatelessWidget {
  const RoleRouter({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final phoneNo = user?.phoneNumber;

    if (user == null || phoneNo == null) {
      return const CustomLoader();
    }

    return FutureBuilder<IdTokenResult>(
      future: user.getIdTokenResult(false), // cached token — no network call
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const CustomLoader();

        final role = snapshot.data!.claims?['role'] as String?;

        // No role → role selection
        if (role == null || role.isEmpty) {
          return UserTypeScreen(
            phoneNo: phoneNo,
            onComplete: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const RoleRouter()),
              );
            },
          );
        }

        // Role known → profile gate for that role
        return _ProfileGate(role: role, phoneNo: phoneNo);
      },
    );
  }
}

/// Decides "complete profile → home" vs "incomplete → SignupScreen".
/// One Firestore stream per signed-in user. No role lookup in Firestore.
class _ProfileGate extends StatelessWidget {
  final String role;
  final String phoneNo;

  const _ProfileGate({required this.role, required this.phoneNo});

  /// Required fields per role for a profile to be considered complete.
  static const Map<String, List<String>> _requiredFields = {
    'doctor': ['name', 'qualification'],
    'patient': ['name'],
    'pharmacist': ['name'],
    'assistant': ['name'],
  };

  @override
  Widget build(BuildContext context) {
    final required = _requiredFields[role];
    if (required == null) {
      // Unknown role — shouldn't happen if set-role validates input
      return SignupScreen(phoneNo: '');
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection(role)
          .doc(phoneNo)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CustomLoader();
        }
        if (snapshot.hasError) return const CustomLoader();

        final data = snapshot.data?.data();
        final complete =
            data != null &&
            required.every((f) => (data[f] as String?)?.isNotEmpty ?? false);

        if (!complete) {
          return SignupScreen(phoneNo: phoneNo);
        }

        return _homeForRole(role);
      },
    );
  }

  Widget _homeForRole(String role) {
    switch (role) {
      case 'doctor':
        return const DoctorHomeScreen();
      case 'patient':
        return PatientHomeScreen();
      case 'pharmacist':
        return const PharmacistHomeScreen();
      case 'assistant':
        return const AssistantHomeScreen();
      default:
        return const DoctorHomeScreen();
    }
  }
}
