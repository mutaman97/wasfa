import 'package:erx/models/onboard_page_model.dart';
import 'package:erx/screens/auth/login_screen.dart';
import 'package:erx/screens/auth/role_router.dart';
import 'package:erx/screens/auth/theme_selection_screen.dart';
import 'package:erx/screens/onboarding_screen.dart';
import 'package:erx/screens/splash/splash_screen_1.dart';
import 'package:erx/utils/color_palette.dart';
import 'package:erx/widgets/customer_loader.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthHandler extends StatefulWidget {
  const AuthHandler({Key? key}) : super(key: key);

  @override
  State<AuthHandler> createState() => _AuthHandlerState();
}

class _AuthHandlerState extends State<AuthHandler> {
  bool _splashDone = false;
  bool _onboardingDone = false;
  bool _themeChosen = false;
  bool _flagLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadOnboardingFlag();

    // ✅ MUST be deferred until after the first frame is built.
    // Calling Navigator.push directly in initState throws:
    //   '!navigator._debugLocked': is not true
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _runSplash();
    });
  }

  Future<void> _loadOnboardingFlag() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _onboardingDone = prefs.getBool('onboarding_seen') ?? false;
      _themeChosen = prefs.getBool('theme_chosen') ?? false;
      _flagLoaded = true;
    });
  }

  Future<void> _runSplash() async {
    // Push splash chain as a route. SplashScreen3 will pop(true) when done.
    await Navigator.of(context).push(
      PageRouteBuilder(
        opaque: true,
        pageBuilder: (_, __, ___) => const SplashScreen1(playAnimation: true),
        transitionDuration: Duration.zero,
      ),
    );
    if (!mounted) return;
    setState(() => _splashDone = true);
  }

  @override
  Widget build(BuildContext context) {
    if (!_splashDone || !_flagLoaded) {
      return const Scaffold(
        backgroundColor: ColorPalette.chineseBlack,
        body: SizedBox.shrink(),
      );
    }

    // theme picker, shown once, right before login
    if (!_themeChosen) {
      return ThemeSelectionScreen(
        onComplete: () {
          if (!mounted) return;
          setState(() => _themeChosen = true);
        },
      );
    }

    if (!_onboardingDone) {
      return OnBoardingScreen(
        pages: [
          OnBoardPageModel(
            image: "assets/lottie/doctor_pad.json",
            isLottie: true,
            title:
                "Get started with standard way of managing your prescription.",
          ),
          OnBoardPageModel(
            image: "assets/lottie/phone_contactless.json",
            isLottie: true,
            title: "Contactless and Convenient way of Managing all your Prescriptions at one place.",
          ),
          OnBoardPageModel(
            image: "assets/lottie/plant_hand.json",
            isLottie: true,
            title: "Who doesn't love trees?! Go digital and take another step towards saving the planet.",
          ),
        ],
        onComplete: () async {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool('onboarding_seen', true);
          if (!mounted) return;
          setState(() => _onboardingDone = true);
        },
      );
    }

    // 🔑 THE CRITICAL PART — this StreamBuilder makes logout work,
    // because when authStateChanges fires with user == null, it renders
    // LoginScreen. But it only works if AuthHandler is the visible route,
    // which is why logout MUST call popUntil(isFirst).
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CustomLoader();
        }
        final user = snapshot.data;
        if (user != null && !user.isAnonymous) {
          return const RoleRouter();
        }
        return LoginScreen();
      },
    );
  }
}
