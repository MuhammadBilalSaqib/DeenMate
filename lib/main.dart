import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'firebase_options.dart';
import 'screens/splash/splash_screen.dart';
import 'screens/onboarding/onboarding_screen_one.dart';
import 'screens/onboarding/onboarding_screen_two.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/main_nav/main_navigation_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/challenges/challenges_screen.dart';
import 'screens/challenges/quran_reading/quran_reading_challenge_screen.dart';
import 'screens/challenges/five_prayers/five_prayers_challenge_screen.dart';
import 'screens/challenges/azkar/azkar_challenge_screen.dart';
import 'screens/challenges/good_deed/good_deed_challenge_screen.dart';
import 'screens/challenges/no_music_lower_gaze/no_music_lower_gaze_challenge_screen.dart';
import 'screens/challenges/full_transformation/full_transformation_challenge_screen.dart';
import 'screens/challenges/challenge_progress_screen.dart';
import 'screens/progress/progress_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'services/notification_service.dart';
import 'screens/admin/admin_panel_screen.dart';
import 'screens/admin/admin_login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    
    // Enable Firestore Offline Persistence
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
  } catch (e) {
    debugPrint("Firebase initialization failed: $e");
  }

  final notificationService = NotificationService();
  await notificationService.init();

  runApp(const DeenMateApp());
}

class DeenMateApp extends StatelessWidget {
  const DeenMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DeenMate',
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFFE7C44D),
        scaffoldBackgroundColor: const Color(0xFF06070A),
        fontFamily: 'Inter',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE7C44D),
          brightness: Brightness.dark,
          primary: const Color(0xFFE7C44D),
        ),
      ),
      home: const SplashScreen(),
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/onboarding-one': (context) => const OnboardingScreenOne(),
        '/onboarding-two': (context) => const OnboardingScreenTwo(),
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
        '/forgot-password': (context) => const ForgotPasswordScreen(),
        '/main-nav': (context) => const MainNavigationScreen(),
        '/home': (context) => const HomeScreen(),
        '/challenges': (context) => const ChallengesScreen(),
        '/quran-reading-challenge': (context) => const QuranReadingChallengeScreen(),
        '/five-prayers-challenge': (context) => const FivePrayersChallengeScreen(),
        '/azkar-challenge': (context) => const AzkarChallengeScreen(),
        '/good-deed-challenge': (context) => const GoodDeedChallengeScreen(),
        '/no-music-challenge': (context) => const NoMusicLowerGazeChallengeScreen(),
        '/full-transformation-challenge': (context) => const FullTransformationChallengeScreen(),
        '/challenge-progress': (context) => const ChallengeProgressScreen(),
        '/progress': (context) => const ProgressScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/admin-login': (context) => const AdminLoginScreen(),
        '/admin-panel': (context) => const AdminPanelScreen(),
      },
    );
  }
}
