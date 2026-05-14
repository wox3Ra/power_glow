import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/app_shell.dart';
import 'screens/onboarding_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  final prefs = await SharedPreferences.getInstance();
  final onboardingDone = prefs.getBool('onboarding_done') ?? false;
  runApp(PowerGlowApp(showOnboarding: !onboardingDone));
}

class PowerGlowApp extends StatelessWidget {
  final bool showOnboarding;
  const PowerGlowApp({required this.showOnboarding, super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PowerGlow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0A0F),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00F5FF),
          surface: Color(0xFF0A0A0F),
        ),
      ),
      home: showOnboarding ? const OnboardingScreen() : const AppShell(),
    );
  }
}
