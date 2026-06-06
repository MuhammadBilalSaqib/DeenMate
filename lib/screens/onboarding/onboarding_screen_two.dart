import 'package:flutter/material.dart';

class OnboardingScreenTwo extends StatelessWidget {
  const OnboardingScreenTwo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF06070A),
      body: SafeArea(
        child: Stack(
          children: [
            // Full dark background
            Positioned.fill(
              child: Container(
                color: const Color(0xFF06070A),
              ),
            ),

            // Background image / mosque silhouette / soft pattern
            Positioned.fill(
              child: Opacity(
                opacity: 0.22,
                child: Image.asset(
                  'assets/images/onboarding2bg.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),

            // Soft top glow
            Positioned(
              top: -80,
              left: -40,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFE7C44D).withOpacity(0.06),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFE7C44D).withOpacity(0.08),
                      blurRadius: 100,
                      spreadRadius: 30,
                    ),
                  ],
                ),
              ),
            ),

            SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 24),

                  const Text(
                    'DeenMate',
                    style: TextStyle(
                      color: Color(0xFFE7C44D),
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                  ),

                  const SizedBox(height: 34),

                  Expanded(
                    child: Stack(
                      children: [
                        // Main content
                        Column(
                          children: [
                            const SizedBox(height: 10),

                            // Main moon image
                            Center(
                              child: Image.asset(
                                'assets/images/onboarding2moon.png',
                                width: 190,
                                height: 190,
                                fit: BoxFit.contain,
                              ),
                            ),

                            const SizedBox(height: 38),

                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 24),
                              child: Text(
                                'Prayer, Quran, and\nChallenges',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Color(0xFFF1F1F1),
                                  fontSize: 28,
                                  fontWeight: FontWeight.w700,
                                  height: 1.08,
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            Padding(
                              padding:
                              const EdgeInsets.symmetric(horizontal: 28),
                              child: Text(
                                'Stay motivated with structured goals\nand community challenges designed to\nelevate your daily practice.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.62),
                                  fontSize: 15,
                                  height: 1.6,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),

                            const Spacer(),

                            // Progress indicators
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 14,
                                  height: 3,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF5B5B5B),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  width: 28,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE7C44D),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  width: 14,
                                  height: 3,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2E2E2E),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 18),

                            // Button
                            Padding(
                              padding:
                              const EdgeInsets.symmetric(horizontal: 20),
                              child: SizedBox(
                                width: double.infinity,
                                height: 54,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFE7C44D),
                                    foregroundColor: const Color(0xFF111111),
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  onPressed: () {
                                    Navigator.pushReplacementNamed(context, '/login');
                                  },
                                  child: const Text(
                                    'Get Started  →',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            TextButton(
                              onPressed: () {
                                Navigator.pushReplacementNamed(context, '/login');
                              },
                              child: Text(
                                'SKIP INTRO',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.55),
                                  fontSize: 11,
                                  letterSpacing: 1.2,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),

                            const SizedBox(height: 22),
                          ],
                        ),

                        // Small sparkle icon top-right
                        Positioned(
                          top: 12,
                          right: 42,
                          child: Icon(
                            Icons.auto_awesome,
                            color: const Color(0xFFE7C44D).withOpacity(0.95),
                            size: 16,
                          ),
                        ),

                        // Small left floating tilted card
                        Positioned(
                          top: 125,
                          left: 36,
                          child: Transform.rotate(
                            angle: -0.22,
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: const Color(0xFF2B2C31),
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.20),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.menu_book_outlined,
                                  color: Color(0xFFD8D8D8),
                                  size: 16,
                                ),
                              ),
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
      ),
    );
  }
}
