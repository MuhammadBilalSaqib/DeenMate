import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../onboarding/onboarding_screen_one.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          // If user is already logged in, go straight to main navigation
          Navigator.pushReplacementNamed(context, '/main-nav');
        } else {
          // Otherwise, show onboarding
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const OnboardingScreenOne(),
            ),
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: const Color(0xFF050608),
        child: Stack(
          children: [
            // Top left soft golden glow
            Positioned(
              top: -120,
              left: -80,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFE0B53A).withOpacity(0.10),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFE0B53A).withOpacity(0.08),
                      blurRadius: 140,
                      spreadRadius: 60,
                    ),
                  ],
                ),
              ),
            ),

            // Center logo glow
            Positioned(
              top: MediaQuery.of(context).size.height * 0.31,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: 108,
                  height: 108,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0B53A).withOpacity(0.06),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFE0B53A).withOpacity(0.18),
                        blurRadius: 45,
                        spreadRadius: 8,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Main content
            SafeArea(
              child: Column(
                children: [
                  const Spacer(flex: 7),

                  // Logo
                  Center(
                    child: Image.asset(
                      'assets/images/logo.png',
                      width: 78,
                      height: 78,
                      fit: BoxFit.contain,
                    ),
                  ),

                  const SizedBox(height: 30),

                  // App Name
                  const Text(
                    'DeenMate',
                    style: TextStyle(
                      color: Color(0xFFE0B53A),
                      fontSize: 38,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                      height: 1,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Subtitle
                  const Text(
                    'YOUR SPIRITUAL SANCTUARY',
                    style: TextStyle(
                      color: Color(0xFF5E5E5E),
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 3.2,
                      height: 1.2,
                    ),
                  ),

                  const Spacer(flex: 7),

                  // Bottom loading section
                  Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 20,
                            height: 2,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE0B53A),
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Container(
                            width: 20,
                            height: 2,
                            decoration: BoxDecoration(
                              color: const Color(0xFF242424),
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'OPENING THE GATES',
                        style: TextStyle(
                          color: Color(0xFF555555),
                          fontSize: 10,
                          fontWeight: FontWeight.w400,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 58),
                ],
              ),
            ),

            // Bottom right moon
            Positioned(
              right: 18,
              bottom: 38,
              child: Opacity(
                opacity: 0.14,
                child: Image.asset(
                  'assets/images/moon.png',
                  width: 92,
                  height: 92,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
