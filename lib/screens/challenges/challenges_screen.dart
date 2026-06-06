import 'package:flutter/material.dart';
import '../../services/challenge_service.dart';
import '../../data/challenge_card_data.dart';
import 'challenge_progress_screen.dart';
import 'challenge_detail_screen.dart';

class ChallengesScreen extends StatelessWidget {
  const ChallengesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF06070A),
      body: SafeArea(
        child: FutureBuilder<List<ChallengeCardData>>(
          future: _loadChallengeCards(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFFE7C44D)),
              );
            }

            final cards = snapshot.data ?? [];
            
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 80),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _TopBar(),
                  const SizedBox(height: 16),

                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ChallengeDetailScreen(challengeId: 6),
                        ),
                      );
                    },
                    child: const _FeaturedChallengeCard(),
                  ),

                  const SizedBox(height: 14),

                  // ── Challenge Progression Banner ──────────────────────
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ChallengeProgressScreen(),
                        ),
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF111215),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFE7C44D).withOpacity(0.35),
                        ),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.play_circle_fill,
                              color: Color(0xFFE7C44D), size: 28),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Continue Challenge Journey',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Track your progress across all 6 challenges',
                                  style: TextStyle(
                                    color: Colors.white38,
                                    fontSize: 9.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right,
                              color: Color(0xFFE7C44D), size: 18),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text(
                        'Active Challenges',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'VIEW ALL',
                        style: TextStyle(
                          color: Color(0xFFE7C44D),
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Dynamic challenge cards
                  ...cards.map((card) => Column(
                        children: [
                          _ChallengeCard(
                            imagePath: card.imagePath,
                            title: card.title,
                            subtitle: card.subtitle,
                            progressText: card.progressText,
                            progressValue: card.progressValue,
                            icon: card.icon,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ChallengeDetailScreen(challengeId: card.challengeId),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 10),
                        ],
                      )),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<List<ChallengeCardData>> _loadChallengeCards() async {
    final service = ChallengeService();
    // await service.initializeChallenges(); // removed auto-init to keep cards clean until enrolled

    final cards = <ChallengeCardData>[];
    
    cards.add(await getChallengeCardData(
      1, 'assets/images/quran.png', 'Quran Reading Challenge', Icons.menu_book_outlined));
    cards.add(await getChallengeCardData(
      2, 'assets/images/namaz.png', '5 Daily Prayers Challenge', Icons.mosque_outlined));
    cards.add(await getChallengeCardData(
      3, 'assets/images/zikr.png', 'Morning & Evening Azkar', Icons.wb_sunny_outlined));
    cards.add(await getChallengeCardData(
      4, 'assets/images/gooddeeds.png', 'Daily Good Deed', Icons.volunteer_activism_outlined));
    cards.add(await getChallengeCardData(
      5, 'assets/images/nomusic.png', 'No Music & Lower Gaze', Icons.visibility_off_outlined));
    cards.add(await getChallengeCardData(
      6, 'assets/images/fulltransformation.png', 'Full Transformation', Icons.local_fire_department_outlined));

    return cards;
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const SizedBox(width: 18), // Placeholder for removed menu icon
        const Text(
          'DeenMate',
          style: TextStyle(
            color: Color(0xFFE7C44D),
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.notifications_none, color: Colors.white, size: 20),
          onPressed: () {
             // Handle notifications
          },
        ),
      ],
    );
  }
}

class _FeaturedChallengeCard extends StatelessWidget {
  const _FeaturedChallengeCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 145,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        image: const DecorationImage(
          image: AssetImage('assets/images/fulltransformation.png'),
          fit: BoxFit.cover,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE7C44D).withOpacity(0.18),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.black.withOpacity(0.15),
              Colors.black.withOpacity(0.72),
            ],
          ),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Featured',
              style: TextStyle(
                color: Color(0xFFE7C44D),
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
            Spacer(),
            Text(
              'Full\nTransformation',
              style: TextStyle(
                color: Colors.white,
                fontSize: 25,
                height: 0.95,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'A complete spiritual reset for your daily habits.',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 10.5,
                height: 1.25,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  final String imagePath;
  final String title;
  final String subtitle;
  final String progressText;
  final double progressValue;
  final IconData icon;
  final VoidCallback onTap;

  const _ChallengeCard({
    required this.imagePath,
    required this.title,
    required this.subtitle,
    required this.progressText,
    required this.progressValue,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Container(
          height: 142,
          decoration: BoxDecoration(
            color: const Color(0xFF111215),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(13),
                ),
                child: Stack(
                  children: [
                    Image.asset(
                      imagePath,
                      height: 76,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                    Container(
                      height: 76,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withOpacity(0.05),
                            Colors.black.withOpacity(0.50),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, color: const Color(0xFFE7C44D), size: 15),
                    const SizedBox(width: 8),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.48),
                              fontSize: 9.5,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Icon(
                      Icons.chevron_right,
                      color: Color(0xFFE7C44D),
                      size: 18,
                    ),
                  ],
                ),
              ),

              const Spacer(),

              Padding(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: LinearProgressIndicator(
                          value: progressValue,
                          minHeight: 4,
                          backgroundColor: const Color(0xFF2A2A2A),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFFE7C44D),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      progressText,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.55),
                        fontSize: 8.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
