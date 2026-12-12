import 'package:erx/app/app_localization.dart';
import 'package:erx/app/app_theme.dart';
import 'package:erx/data/cubits/system/app_theme_cubit.dart';
import 'package:erx/data/cubits/system/drug_interaction/drug_interaction_cubit.dart';
import 'package:erx/handlers/auth_handler.dart';
import 'package:erx/providers/locale_provider.dart';
import 'package:erx/screens/splash/splash_screen_1.dart';
// import 'package:erx/utils/color_palette.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Wait for Firebase to fully initialize
  await Firebase.initializeApp();

  // 👇 Initialize SharedPreferences once, before runApp
  final prefs = await SharedPreferences.getInstance();

  // Transparent status bar
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
  );
  // 👇 Inject SharedPreferences into the widget tree
  runApp(Provider<SharedPreferences>.value(value: prefs, child: const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Provide BOTH the Cubit and the LocaleProvider
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AppThemeCubit()),
        BlocProvider(create: (_) => DrugInteractionCubit()),
      ],

      // 3. Wrap MaterialApp with ChangeNotifierProvider
      child: ChangeNotifierProvider(
        create: (_) => LocaleProvider(),
        child: Consumer<LocaleProvider>(
          builder: (context, localeProvider, child) {
            // Watch the AppThemeCubit to rebuild when the theme changes
            final currentTheme = context.watch<AppThemeCubit>().state;

            return MaterialApp(
              // 4. Dynamically change the locale based on the provider
              locale: localeProvider.locale,

              localizationsDelegates: const [
                AppLocalization.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: const [Locale('en', 'US'), Locale('ar', 'SD')],

              // Use themeMode to tell Flutter which theme to use
              themeMode: currentTheme == AppTheme.dark
                  ? ThemeMode.dark
                  : ThemeMode.light,

              // Define the light theme
              theme: appThemeData[AppTheme.light],
              // Define the dark theme
              darkTheme: appThemeData[AppTheme.dark],

              // theme: ThemeData(
              //   colorScheme: ColorScheme.fromSwatch().copyWith(
              //     secondary: ColorPalette.malachiteGreen,
              //     primary: ColorPalette.malachiteGreen,
              //   ),
              // ),
              title: "Wasfa",
              debugShowCheckedModeBanner: false,
              home: const AuthHandler(), // 👈 root, never destroyed
            );
          },
        ),
      ),
    );
  }
}
