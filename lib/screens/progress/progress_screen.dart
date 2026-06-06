import 'package:flutter/material.dart';
import '../../services/challenge_service.dart';
import '../../models/challenge_model.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Badge definitions — all earned from real SQLite data
// ─────────────────────────────────────────────────────────────────────────────
class _BadgeDef {
  final String name;
  final String desc;
  final IconData icon;
  final Color color;
  final bool Function(List<Map<String, dynamic>?> data) unlocked;

  const _BadgeDef({
    required this.name,
    required this.desc,
    required this.icon,
    required this.color,
    required this.unlocked,
  });
}

final List<_BadgeDef> _allBadges = [
  _BadgeDef(
    name: 'FIRST STEP',
    desc: 'Started your first challenge',
    icon: Icons.directions_walk_rounded,
    color: const Color(0xFF4CAF50),
    unlocked: (d) => d.any((c) => c != null),
  ),
  _BadgeDef(
    name: 'QURAN LOVER',
    desc: 'Enrolled in Quran Reading',
    icon: Icons.menu_book_rounded,
    color: const Color(0xFF2196F3),
    unlocked: (d) => d[0] != null,
  ),
  _BadgeDef(
    name: 'PRAYER GUARD',
    desc: 'Enrolled in 5 Daily Prayers',
    icon: Icons.access_time_rounded,
    color: const Color(0xFF9C27B0),
    unlocked: (d) => d[1] != null,
  ),
  _BadgeDef(
    name: 'DHIKR KEEPER',
    desc: 'Enrolled in Morning & Evening Azkar',
    icon: Icons.favorite_rounded,
    color: const Color(0xFFE91E63),
    unlocked: (d) => d[2] != null,
  ),
  _BadgeDef(
    name: 'KIND SOUL',
    desc: 'Enrolled in Daily Good Deed',
    icon: Icons.volunteer_activism_rounded,
    color: const Color(0xFF00BCD4),
    unlocked: (d) => d[3] != null,
  ),
  _BadgeDef(
    name: 'PURE HEART',
    desc: 'Enrolled in No Music & Lower Gaze',
    icon: Icons.music_off_rounded,
    color: const Color(0xFFFF5722),
    unlocked: (d) => d[4] != null,
  ),
  _BadgeDef(
    name: 'TRANSFORMER',
    desc: 'Enrolled in Full Transformation',
    icon: Icons.local_fire_department_rounded,
    color: const Color(0xFFE7C44D),
    unlocked: (d) => d[5] != null,
  ),
  _BadgeDef(
    name: 'WEEK WARRIOR',
    desc: 'Completed 7 days in any challenge',
    icon: Icons.military_tech_rounded,
    color: const Color(0xFF4CAF50),
    unlocked: (d) => d.any((c) {
      if (c == null) return false;
      final completed = (c['isChallengeCompleted'] as int) == 1
          ? (c['totalDays'] as int)
          : (c['currentDay'] as int) - 1;
      return completed >= 7;
    }),
  ),
  _BadgeDef(
    name: 'HALFWAY THERE',
    desc: 'Reached Day 8 in any challenge',
    icon: Icons.trending_up_rounded,
    color: const Color(0xFFFF9800),
    unlocked: (d) => d.any((c) {
      if (c == null) return false;
      final completed = (c['isChallengeCompleted'] as int) == 1
          ? (c['totalDays'] as int)
          : (c['currentDay'] as int) - 1;
      return completed >= 8;
    }),
  ),
  _BadgeDef(
    name: 'STREAK MASTER',
    desc: 'Achieved a 5-day streak',
    icon: Icons.whatshot_rounded,
    color: const Color(0xFFFF6B35),
    unlocked: (d) => d.any((c) => c != null && (c['streak'] as int) >= 5),
  ),
  _BadgeDef(
    name: 'CHAMPION',
    desc: 'Completed all 15 days of a challenge',
    icon: Icons.emoji_events_rounded,
    color: const Color(0xFFE7C44D),
    unlocked: (d) =>
        d.any((c) => c != null && (c['isChallengeCompleted'] as int) == 1),
  ),
  _BadgeDef(
    name: 'ALL ROUNDER',
    desc: 'Started all 6 challenges',
    icon: Icons.all_inclusive_rounded,
    color: const Color(0xFF9C27B0),
    unlocked: (d) => d.every((c) => c != null),
  ),
];

// ─────────────────────────────────────────────────────────────────────────────
// Level system based on total completed days
// ─────────────────────────────────────────────────────────────────────────────
class _Level {
  final String title;
  final String subtitle;
  final Color color;
  final IconData icon;
  const _Level(this.title, this.subtitle, this.color, this.icon);
}

_Level _computeLevel(int totalDays, int completedChallenges) {
  if (completedChallenges >= 6) {
    return const _Level('Master of Deen', 'All 6 Challenges Complete',
        Color(0xFFE7C44D), Icons.workspace_premium_rounded);
  }
  if (totalDays >= 60) {
    return const _Level('The Champion', 'Exceptional dedication',
        Color(0xFF9C27B0), Icons.emoji_events_rounded);
  }
  if (totalDays >= 45) {
    return const _Level('Spiritual Warrior', 'Consistent & strong',
        Color(0xFFFF5722), Icons.local_fire_department_rounded);
  }
  if (totalDays >= 30) {
    return const _Level('The Devoted', 'Steady on the path',
        Color(0xFF2196F3), Icons.star_rounded);
  }
  if (totalDays >= 15) {
    return const _Level('The Committed', 'Building strong habits',
        Color(0xFF4CAF50), Icons.trending_up_rounded);
  }
  if (totalDays >= 7) {
    return const _Level('The Consistent', 'One week of effort',
        Color(0xFF00BCD4), Icons.check_circle_rounded);
  }
  if (totalDays >= 1) {
    return const _Level('The Beginner', 'Taking the first steps',
        Color(0xFF8BC34A), Icons.directions_walk_rounded);
  }
  return const _Level('The Seeker', 'Begin your journey',
      Colors.white38, Icons.search_rounded);
}

// ─────────────────────────────────────────────────────────────────────────────
// Motivational quotes
// ─────────────────────────────────────────────────────────────────────────────
String _getQuote(int totalDays, int completedChallenges, int bestStreak) {
  if (completedChallenges >= 6) {
    return '"Indeed, those who have said, Our Lord is Allah, and then remained on a right course — the angels will descend upon them." — Quran 41:30\n\nYou have proven your commitment. Never stop.';
  }
  if (completedChallenges >= 3) {
    return '"The most beloved deeds to Allah are those done consistently, even if they are small."\n— Prophet Muhammad ﷺ\n\nYou are building something beautiful.';
  }
  if (bestStreak >= 7) {
    return '"Verily, with hardship comes ease." — Quran 94:5\n\nYour streak shows true dedication. Keep protecting it — one day at a time.';
  }
  if (totalDays >= 7) {
    return '"Allah does not burden a soul beyond that it can bear." — Quran 2:286\n\nYou have proven you can handle this. Push forward!';
  }
  if (totalDays >= 1) {
    return '"The journey of a thousand miles begins with a single step."\n\nYou have started. That is already more than most. Keep going!';
  }
  return '"Whoever treads a path in search of knowledge, Allah will make easy for him a path to Paradise." — Prophet Muhammad ﷺ\n\nYour first challenge awaits. Begin today.';
}

// ─────────────────────────────────────────────────────────────────────────────
// PROGRESS SCREEN
// ─────────────────────────────────────────────────────────────────────────────
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  final ChallengeService _service = ChallengeService();

  bool _isLoading = true;
  // Index matches allChallenges list; null = not enrolled
  List<Map<String, dynamic>?> _challengeData = List.filled(6, null);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final results = await Future.wait(
      allChallenges.map((def) => _service.getChallengeById(def.id)),
    );
    if (mounted) {
      setState(() {
        _challengeData = results;
        _isLoading = false;
      });
    }
  }

  // ── Computed stats ──────────────────────────────────────────
  int get _totalCompletedDays {
    int total = 0;
    for (int i = 0; i < _challengeData.length; i++) {
      final c = _challengeData[i];
      if (c == null) continue;
      if ((c['isChallengeCompleted'] as int) == 1) {
        total += (c['totalDays'] as int);
      } else {
        total += ((c['currentDay'] as int) - 1).clamp(0, 15);
      }
    }
    return total;
  }

  int get _completedChallenges =>
      _challengeData.where((c) => c != null && (c['isChallengeCompleted'] as int) == 1).length;

  int get _startedChallenges =>
      _challengeData.where((c) => c != null).length;

  int get _bestStreak {
    int best = 0;
    for (final c in _challengeData) {
      if (c == null) continue;
      final s = c['streak'] as int;
      if (s > best) best = s;
    }
    return best;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF06070A),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFFE7C44D)),
        ),
      );
    }

    final totalDays = _totalCompletedDays;
    final completedChallenges = _completedChallenges;
    final bestStreak = _bestStreak;
    final level = _computeLevel(totalDays, completedChallenges);
    final quote = _getQuote(totalDays, completedChallenges, bestStreak);

    // Earned badges
    final earnedBadges = _allBadges
        .map((b) => (def: b, earned: b.unlocked(_challengeData)))
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFF06070A),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          color: const Color(0xFFE7C44D),
          backgroundColor: const Color(0xFF111215),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Top bar ──────────────────────────────────
                _TopBar(),
                const SizedBox(height: 18),

                // ── Level / rank card ─────────────────────────
                _LevelCard(
                  level: level,
                  totalDays: totalDays,
                  bestStreak: bestStreak,
                  startedChallenges: _startedChallenges,
                  completedChallenges: completedChallenges,
                ),
                const SizedBox(height: 24),

                // ── Section: Challenges overview ──────────────
                _SectionHeader(
                  title: 'CHALLENGES OVERVIEW',
                  trailing: '$_startedChallenges / 6 Started',
                ),
                const SizedBox(height: 12),

                for (int i = 0; i < allChallenges.length; i++) ...[
                  _ChallengeProgressCard(
                    definition: allChallenges[i],
                    data: _challengeData[i],
                  ),
                  const SizedBox(height: 10),
                ],

                const SizedBox(height: 20),

                // ── Section: Badges ───────────────────────────
                _SectionHeader(
                  title: 'BADGES EARNED',
                  trailing:
                      '${earnedBadges.where((b) => b.earned).length} / ${earnedBadges.length}',
                ),
                const SizedBox(height: 12),

                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: earnedBadges.length,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.88,
                  ),
                  itemBuilder: (context, index) => _BadgeTile(
                    def: earnedBadges[index].def,
                    earned: earnedBadges[index].earned,
                  ),
                ),

                const SizedBox(height: 24),

                // ── Section: Motivational quote ───────────────
                _SectionHeader(title: 'SPIRITUAL INSIGHT'),
                const SizedBox(height: 12),
                _MotivationalCard(quote: quote),

                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// WIDGETS
// ─────────────────────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const SizedBox(width: 48), // Spacer for center alignment
        const Text(
          'DeenMate',
          style: TextStyle(
            color: Color(0xFFE7C44D),
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.notifications_none, color: Colors.white, size: 20),
          onPressed: () {
            _showNotificationsBottomSheet(context);
          },
        ),
      ],
    );
  }

  void _showNotificationsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF111215),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Spiritual Reminders",
                    style: TextStyle(
                      color: Color(0xFFE7C44D),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white54, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _notificationItem(
                Icons.local_fire_department,
                "Streak Warning",
                "You haven't completed your daily challenge yet. Complete it soon to keep your streak alive!",
                Colors.orange,
              ),
              _notificationItem(
                Icons.mosque,
                "Prayer Time",
                "It's almost time for the next prayer. Take a moment to connect with Allah.",
                const Color(0xFFE7C44D),
              ),
              _notificationItem(
                Icons.warning_amber_rounded,
                "Don't lose progress!",
                "If you miss today, your 15-day streak will reset to Day 1. Stay consistent!",
                Colors.redAccent,
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  Widget _notificationItem(IconData icon, String title, String subtitle, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? trailing;
  const _SectionHeader({required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFFE7C44D),
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.3,
          ),
        ),
        if (trailing != null)
          Text(
            trailing!,
            style: TextStyle(
              color: Colors.white.withOpacity(0.35),
              fontSize: 11,
            ),
          ),
      ],
    );
  }
}

// ── Level card ──────────────────────────────────────────────────────────────

class _LevelCard extends StatelessWidget {
  final _Level level;
  final int totalDays;
  final int bestStreak;
  final int startedChallenges;
  final int completedChallenges;

  const _LevelCard({
    required this.level,
    required this.totalDays,
    required this.bestStreak,
    required this.startedChallenges,
    required this.completedChallenges,
  });

  @override
  Widget build(BuildContext context) {
    // Progress toward next level (max ~90 total days across 6 challenges)
    final levelProgress = (totalDays / 90).clamp(0.0, 1.0);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF111215),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: level.color.withOpacity(0.3),
        ),
      ),
      child: Column(
        children: [
          // Icon + title
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: level.color.withOpacity(0.12),
                ),
              ),
              Icon(level.icon, color: level.color, size: 38),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            level.title,
            style: TextStyle(
              color: level.color,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            level.subtitle,
            style: const TextStyle(color: Colors.white38, fontSize: 12),
          ),
          const SizedBox(height: 16),

          // XP bar
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: levelProgress,
                    minHeight: 7,
                    backgroundColor: Colors.white10,
                    valueColor:
                        AlwaysStoppedAnimation(level.color),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '$totalDays / 90 days',
                style: TextStyle(
                  color: level.color.withOpacity(0.7),
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Stats row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _StatPill(
                icon: Icons.local_fire_department_rounded,
                iconColor: const Color(0xFFFF6B35),
                value: '$bestStreak',
                label: 'BEST STREAK',
              ),
              Container(
                  width: 1, height: 36, color: Colors.white10),
              _StatPill(
                icon: Icons.check_circle_rounded,
                iconColor: const Color(0xFF4CAF50),
                value: '$totalDays',
                label: 'DAYS DONE',
              ),
              Container(
                  width: 1, height: 36, color: Colors.white10),
              _StatPill(
                icon: Icons.emoji_events_rounded,
                iconColor: const Color(0xFFE7C44D),
                value: '$completedChallenges / 6',
                label: 'COMPLETED',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;
  const _StatPill({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: iconColor, size: 18),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w800)),
        Text(label,
            style: const TextStyle(
                color: Colors.white38, fontSize: 8, letterSpacing: 0.8)),
      ],
    );
  }
}

// ── Challenge progress card ─────────────────────────────────────────────────

class _ChallengeProgressCard extends StatelessWidget {
  final ChallengeDefinition definition;
  final Map<String, dynamic>? data;

  const _ChallengeProgressCard({
    required this.definition,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    final isEnrolled = data != null;
    final isCompleted =
        isEnrolled && (data!['isChallengeCompleted'] as int) == 1;
    final currentDay = isEnrolled ? (data!['currentDay'] as int) : 0;
    final totalDays = definition.totalDays;
    final streak = isEnrolled ? (data!['streak'] as int) : 0;
    final isCompletedToday =
        isEnrolled && (data!['isCompletedToday'] as int) == 1;

    final completedDays = isCompleted
        ? totalDays
        : isEnrolled
            ? (currentDay - 1).clamp(0, totalDays)
            : 0;

    final progress =
        totalDays > 0 ? completedDays / totalDays : 0.0;

    Color statusColor;
    String statusLabel;
    IconData statusIcon;
    if (!isEnrolled) {
      statusColor = Colors.white24;
      statusLabel = 'NOT STARTED';
      statusIcon = Icons.lock_outline_rounded;
    } else if (isCompleted) {
      statusColor = const Color(0xFF4CAF50);
      statusLabel = 'COMPLETED';
      statusIcon = Icons.check_circle_rounded;
    } else if (isCompletedToday) {
      statusColor = const Color(0xFFE7C44D);
      statusLabel = 'DONE TODAY';
      statusIcon = Icons.star_rounded;
    } else {
      statusColor = const Color(0xFF2196F3);
      statusLabel = 'IN PROGRESS';
      statusIcon = Icons.play_circle_rounded;
    }

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111215),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isEnrolled
              ? statusColor.withOpacity(0.2)
              : Colors.white.withOpacity(0.04),
        ),
      ),
      child: Column(
        children: [
          // Top: image + info row
          Row(
            children: [
              // Challenge image
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(13),
                  bottomLeft: Radius.circular(13),
                ),
                child: ColorFiltered(
                  colorFilter: isEnrolled
                      ? const ColorFilter.mode(
                          Colors.transparent, BlendMode.multiply)
                      : const ColorFilter.matrix([
                          0.33, 0.33, 0.33, 0, 0,
                          0.33, 0.33, 0.33, 0, 0,
                          0.33, 0.33, 0.33, 0, 0,
                          0,    0,    0,    1, 0,
                        ]),
                  child: Image.asset(
                    definition.imagePath,
                    width: 76,
                    height: 76,
                    fit: BoxFit.cover,
                  ),
                ),
              ),

              // Info
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Status badge + streak
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(statusIcon,
                                    color: statusColor, size: 10),
                                const SizedBox(width: 3),
                                Text(
                                  statusLabel,
                                  style: TextStyle(
                                    color: statusColor,
                                    fontSize: 8,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (streak > 0) ...[
                            const Spacer(),
                            Row(
                              children: [
                                const Icon(
                                    Icons.local_fire_department_rounded,
                                    color: Color(0xFFFF6B35),
                                    size: 12),
                                const SizedBox(width: 2),
                                Text(
                                  '$streak',
                                  style: const TextStyle(
                                    color: Color(0xFFFF6B35),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 6),

                      // Name
                      Text(
                        definition.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color:
                              isEnrolled ? Colors.white : Colors.white38,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),

                      // Day info
                      Text(
                        isEnrolled
                            ? isCompleted
                                ? 'All $totalDays days complete'
                                : 'Day $currentDay of $totalDays'
                            : '15-day challenge',
                        style: TextStyle(
                          color:
                              isEnrolled ? Colors.white54 : Colors.white24,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Day dots + progress bar
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Progress bar
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: progress.toDouble(),
                          minHeight: 5,
                          backgroundColor: Colors.white10,
                          valueColor:
                              AlwaysStoppedAnimation(statusColor),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isEnrolled
                          ? '$completedDays/$totalDays days'
                          : '0/$totalDays days',
                      style: TextStyle(
                        color: statusColor.withOpacity(0.7),
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Day dots (15 dots, filled = completed)
                _DayDots(
                  totalDays: totalDays,
                  completedDays: completedDays,
                  currentDay: isEnrolled ? currentDay : 0,
                  activeColor: statusColor,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// 15 dots showing which days are done
class _DayDots extends StatelessWidget {
  final int totalDays;
  final int completedDays;
  final int currentDay;
  final Color activeColor;

  const _DayDots({
    required this.totalDays,
    required this.completedDays,
    required this.currentDay,
    required this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: List.generate(totalDays, (i) {
        final dayNum = i + 1;
        final isDone = dayNum <= completedDays;
        final isCurrent = dayNum == currentDay && !isDone;

        return Tooltip(
          message: 'Day $dayNum',
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 13,
            height: 13,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDone
                  ? activeColor
                  : isCurrent
                      ? activeColor.withOpacity(0.35)
                      : Colors.white10,
              border: isCurrent
                  ? Border.all(color: activeColor, width: 1.5)
                  : null,
            ),
            child: isDone
                ? Icon(Icons.check, size: 8, color: Colors.black.withOpacity(0.7))
                : null,
          ),
        );
      }),
    );
  }
}

// ── Badge tile ──────────────────────────────────────────────────────────────

class _BadgeTile extends StatelessWidget {
  final _BadgeDef def;
  final bool earned;

  const _BadgeTile({required this.def, required this.earned});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: earned
            ? def.color.withOpacity(0.08)
            : const Color(0xFF0F0F12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: earned
              ? def.color.withOpacity(0.35)
              : Colors.white.withOpacity(0.06),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              if (earned)
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: def.color.withOpacity(0.15),
                  ),
                ),
              Icon(
                earned ? def.icon : Icons.lock_rounded,
                color: earned ? def.color : Colors.white24,
                size: earned ? 26 : 20,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              def.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: TextStyle(
                color: earned ? Colors.white : Colors.white24,
                fontSize: 8,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ),
          if (earned)
            Padding(
              padding: const EdgeInsets.only(top: 2, left: 4, right: 4),
              child: Text(
                def.desc,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white38,
                  fontSize: 7,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Motivational card ───────────────────────────────────────────────────────

class _MotivationalCard extends StatelessWidget {
  final String quote;
  const _MotivationalCard({required this.quote});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF111215),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFE7C44D).withOpacity(0.18),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.format_quote_rounded,
                color: const Color(0xFFE7C44D).withOpacity(0.6),
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'KEEP GOING',
                style: TextStyle(
                  color: Color(0xFFE7C44D),
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            quote,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
              height: 1.65,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}
