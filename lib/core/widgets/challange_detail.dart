import 'package:flutter/material.dart';

class ChallengeTask {
  final String title;
  final String subtitle;
  final bool completed;
  final bool locked;

  const ChallengeTask({
    required this.title,
    required this.subtitle,
    this.completed = false,
    this.locked = false,
  });
}

class ChallengeDetailLayout extends StatelessWidget {
  final String challengeTitle;
  final String inspiration;
  final String streak;
  final String dayText;
  final double progress;
  final List<ChallengeTask> tasks;
  final String milestoneText;

  const ChallengeDetailLayout({
    super.key,
    required this.challengeTitle,
    required this.inspiration,
    required this.streak,
    required this.dayText,
    required this.progress,
    required this.tasks,
    required this.milestoneText,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF06070A),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 90),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _topBar(context),
              const SizedBox(height: 18),
              _inspirationCard(),
              const SizedBox(height: 14),
              _streakCard(),
              const SizedBox(height: 14),
              _progressCard(),
              const SizedBox(height: 18),
              _tasksHeader(),
              const SizedBox(height: 10),
              ...tasks.map((task) => _taskTile(task)),
              const SizedBox(height: 16),
              _milestoneCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topBar(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.arrow_back, color: Color(0xFFE7C44D), size: 18),
        ),
        const Text(
          'DeenMate',
          style: TextStyle(
            color: Color(0xFFE7C44D),
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        const Icon(Icons.notifications_none, color: Color(0xFFE7C44D), size: 18),
      ],
    );
  }

  Widget _inspirationCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: const Color(0xFF111215),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          const Text(
            'DAILY INSPIRATION',
            style: TextStyle(
              color: Color(0xFFE7C44D),
              fontSize: 8,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            inspiration,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '— Quran & Hadith Reminder',
            style: TextStyle(
              color: Colors.white38,
              fontSize: 9,
            ),
          ),
        ],
      ),
    );
  }

  Widget _streakCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        color: const Color(0xFFEDEBE6),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          const Icon(Icons.local_fire_department, color: Color(0xFFE7C44D)),
          const SizedBox(height: 4),
          Text(
            streak,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Text(
            'DAY STREAK',
            style: TextStyle(
              color: Colors.black54,
              fontSize: 9,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _progressCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF151619),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            challengeTitle,
            style: const TextStyle(
              color: Color(0xFFE7C44D),
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Consistency is the most blessed hour.',
            style: TextStyle(
              color: Colors.white60,
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'PROGRESS',
                style: TextStyle(color: Colors.white38, fontSize: 8),
              ),
              Text(
                '${(progress * 100).round()}%',
                style: const TextStyle(color: Color(0xFFE7C44D), fontSize: 10),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: progress,
            minHeight: 4,
            backgroundColor: const Color(0xFF2B2B2B),
            valueColor: const AlwaysStoppedAnimation(Color(0xFFE7C44D)),
          ),
        ],
      ),
    );
  }

  Widget _tasksHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          "Today’s Station",
          style: TextStyle(color: Colors.white, fontSize: 12),
        ),
        Text(
          dayText,
          style: const TextStyle(color: Colors.white38, fontSize: 9),
        ),
      ],
    );
  }

  Widget _taskTile(ChallengeTask task) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: task.completed
            ? const Color(0xFFFFF7DD)
            : const Color(0xFF151619),
        borderRadius: BorderRadius.circular(10),
        border: task.completed
            ? Border.all(color: const Color(0xFFE7C44D))
            : null,
      ),
      child: Row(
        children: [
          Icon(
            task.locked
                ? Icons.lock_outline
                : task.completed
                ? Icons.check_circle
                : Icons.circle_outlined,
            color: task.completed
                ? const Color(0xFFE7C44D)
                : Colors.white30,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: TextStyle(
                    color: task.completed ? Colors.black : Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  task.subtitle,
                  style: TextStyle(
                    color: task.completed ? Colors.black54 : Colors.white30,
                    fontSize: 8.5,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.more_vert, color: Colors.white24, size: 16),
        ],
      ),
    );
  }

  Widget _milestoneCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF151619),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              milestoneText,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 11,
                height: 1.4,
              ),
            ),
          ),
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A2A),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.shield_outlined, color: Color(0xFFE7C44D)),
          ),
        ],
      ),
    );
  }
}