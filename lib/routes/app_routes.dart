import 'package:flutter/material.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/onboarding/onboarding_screen_one.dart';
import '../screens/onboarding/onboarding_screen_two.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/signup_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/main_nav/main_navigation_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/challenges/challenges_screen.dart';
import '../screens/challenges/challenge_progress_screen.dart';
import '../screens/progress/progress_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/challenges/quran_reading/quran_reading_challenge_screen.dart';
import '../screens/challenges/five_prayers/five_prayers_challenge_screen.dart';
import '../screens/challenges/azkar/azkar_challenge_screen.dart';
import '../screens/challenges/good_deed/good_deed_challenge_screen.dart';
import '../screens/challenges/no_music_lower_gaze/no_music_lower_gaze_challenge_screen.dart';
import '../screens/challenges/full_transformation/full_transformation_challenge_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String onboardingOne = '/onboarding-one';
  static const String onboardingTwo = '/onboarding-two';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String forgotPassword = '/forgot-password';
  static const String mainNav = '/main-nav';
  static const String home = '/home';
  static const String challenges = '/challenges';
  static const String challengeProgress = '/challenge-progress';
  static const String progress = '/progress';
  static const String profile = '/profile';
  static const String quranReading = '/quran-reading';
  static const String fivePrayers = '/five-prayers';
  static const String azkar = '/azkar';
  static const String goodDeed = '/good-deed';
  static const String noMusic = '/no-music';
  static const String fullTransformation = '/full-transformation';

  static Map<String, WidgetBuilder> get routes => {
        splash: (context) => const SplashScreen(),
        onboardingOne: (context) => const OnboardingScreenOne(),
        onboardingTwo: (context) => const OnboardingScreenTwo(),
        login: (context) => const LoginScreen(),
        signup: (context) => const SignupScreen(),
        forgotPassword: (context) => const ForgotPasswordScreen(),
        mainNav: (context) => const MainNavigationScreen(),
        home: (context) => HomeScreen(),
        challenges: (context) => const ChallengesScreen(),
        challengeProgress: (context) => const ChallengeProgressScreen(),
        progress: (context) => const ProgressScreen(),
        profile: (context) => const ProfileScreen(),
        quranReading: (context) => const QuranReadingChallengeScreen(),
        fivePrayers: (context) => const FivePrayersChallengeScreen(),
        azkar: (context) => const AzkarChallengeScreen(),
        goodDeed: (context) => const GoodDeedChallengeScreen(),
        noMusic: (context) => const NoMusicLowerGazeChallengeScreen(),
        fullTransformation: (context) =>
            const FullTransformationChallengeScreen(),
      };
}
