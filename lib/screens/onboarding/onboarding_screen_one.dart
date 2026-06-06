import 'package:flutter/material.dart';
import 'onboarding_screen_two.dart';

class OnboardingScreenOne extends StatelessWidget {
  const OnboardingScreenOne({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF06070A),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 22),

            // Top icon box
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFF111215),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFFE1C04E).withOpacity(0.35),
                  width: 1,
                ),
              ),
              child: const Center(
                child: Icon(
                  Icons.star_border_rounded,
                  color: Color(0xFFE1C04E),
                  size: 18,
                ),
              ),
            ),

            const SizedBox(height: 14),

            // App name
            const Text(
              'DeenMate',
              style: TextStyle(
                color: Color(0xFFE7C44D),
                fontSize: 17,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
            ),

            const SizedBox(height: 28),

            // Main image card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 14),
              height: 270,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF101114),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.18),
                    blurRadius: 12,
                    spreadRadius: 1,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(
                'assets/images/onboarding1.png',
                fit: BoxFit.cover,
              ),
            ),

            const SizedBox(height: 28),

            // Heading
            const Text(
              'Build Daily',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                height: 1.15,
                fontWeight: FontWeight.w400,
              ),
            ),

            const SizedBox(height: 2),

            const Text(
              'Islamic Habits',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFFE1C04E),
                fontSize: 24,
                height: 1.15,
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 14),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 34),
              child: Text(
                'Start your journey towards spiritual\nconsistency and discipline.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.58),
                  fontSize: 12.5,
                  height: 1.45,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),

            const SizedBox(height: 22),

            // Dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 18,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE1C04E),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFF5A5A5A),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFF5A5A5A),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ],
            ),

            const Spacer(),

            // Next button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: SizedBox(
                width: double.infinity,
                height: 48,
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
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const OnboardingScreenTwo(),
                      ),
                    );
                  },
                  child: const Text(
                    'NEXT  →',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 14),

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

            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
