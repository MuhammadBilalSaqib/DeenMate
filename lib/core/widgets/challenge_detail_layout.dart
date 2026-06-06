import 'package:flutter/material.dart';
import '../../models/challenge_model.dart';
import '../../models/task_model.dart';
import '../../services/challenge_service.dart';

// Completion quotes per challenge
const Map<int, String> _completionQuotes = {
  1: '"The one who recites the Quran and is proficient in it will be with the noble, righteous scribes (angels)."\n— Prophet Muhammad ﷺ\n\nYou have built a lifelong habit of Quran recitation. May Allah make it a light for you in this life and the next.',
  2: '"The first thing the servant will be asked about on the Day of Judgment is his prayer."\n— Prophet Muhammad ﷺ\n\nYou have guarded your 5 daily prayers for 15 days. This is the pillar of your Deen — never let it fall.',
  3: '"Verily, in the remembrance of Allah do hearts find rest."\n— Quran 13:28\n\nFor 15 days you protected your morning and evening with Allah\'s remembrance. Keep your tongue moist with Dhikr — always.',
  4: '"The best of people are those most beneficial to others."\n— Prophet Muhammad ﷺ\n\nFor 15 days you spread goodness in the world. Every smile, every helping hand, every kind word — Allah saw it all.',
  5: '"Whoever gives up something for the sake of Allah, Allah will replace it with something better."\n— Prophet Muhammad ﷺ\n\nYou purified your senses for 15 days. May Allah fill the space with His light and remembrance.',
  6: '"Indeed, Allah loves those who repent and those who purify themselves."\n— Quran 2:222\n\nYou have completed the Full Transformation! 15 days of prayers, Quran, Azkar, and charity. You are a new person — never look back.',
};

Color _difficultyColor(String d) {
  switch (d.toLowerCase()) {
    case 'easy':   return const Color(0xFF4CAF50);
    case 'medium': return const Color(0xFFFF9800);
    case 'hard':   return const Color(0xFFF44336);
    case 'expert': return const Color(0xFF9C27B0);
    default:       return const Color(0xFFE7C44D);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ROOT WIDGET — manages state and delegates to 3 view widgets
// ─────────────────────────────────────────────────────────────────────────────

class ChallengeDetailLayout extends StatefulWidget {
  final ChallengeDefinition definition;

  const ChallengeDetailLayout({super.key, required this.definition});

  @override
  State<ChallengeDetailLayout> createState() => _ChallengeDetailLayoutState();
}

class _ChallengeDetailLayoutState extends State<ChallengeDetailLayout> {
  final ChallengeService _service = ChallengeService();

  bool _isLoading = true;
  Map<String, dynamic>? _challenge;
  List<TaskModel> _tasks = [];
  bool _streakBroken = false;
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    final streakBroken =
        await _service.checkAndResetIfMissed(widget.definition.id);
    final challenge = await _service.getChallengeById(widget.definition.id);

    List<TaskModel> tasks = [];
    if (challenge != null &&
        (challenge['isChallengeCompleted'] as int) == 0) {
      tasks = await _service.getTodayTasks(
        widget.definition.id,
        challenge['currentDay'] as int,
      );
    }

    if (mounted) {
      setState(() {
        _challenge = challenge;
        _tasks = tasks;
        _streakBroken = streakBroken;
        _isLoading = false;
      });
    }
  }

  // Called when user taps "START CHALLENGE"
  Future<void> _enroll() async {
    setState(() => _isBusy = true);
    await _service.enrollChallenge(widget.definition.id);
    await _loadData();
    if (mounted) setState(() => _isBusy = false);
  }

  // Called when user taps a task checkbox
  Future<void> _onTaskToggle(TaskModel task) async {
    if (task.id == null) return;
    await _service.toggleTask(task.id!, !task.isCompleted);
    final updated = await _service.getTodayTasks(
      widget.definition.id,
      _challenge!['currentDay'] as int,
    );
    if (mounted) setState(() => _tasks = updated);
  }

  // Called when user taps "COMPLETE DAY"
  Future<void> _completeDay() async {
    final allDone = _tasks.every((t) => t.isCompleted);
    if (!allDone) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Complete all tasks first!'),
            backgroundColor: Color(0xFF1A1A1E),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }

    setState(() => _isBusy = true);
    final completedDay = _challenge!['currentDay'] as int;
    final updated = await _service.completeToday(widget.definition.id);

    List<TaskModel> newTasks = [];
    final isFullyDone = (updated['isChallengeCompleted'] as int) == 1;

    if (!isFullyDone) {
      newTasks = await _service.getTodayTasks(
        widget.definition.id,
        updated['currentDay'] as int,
      );
    }

    if (mounted) {
      setState(() {
        _challenge = updated;
        _tasks = newTasks;
        _isBusy = false;
      });

      // Show day-complete dialog only when challenge is NOT fully done
      // (the completion screen is handled automatically in build() when
      //  isChallengeCompleted == 1)
      if (!isFullyDone) {
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => _DayCompleteDialog(
            dayCompleted: completedDay,
            streak: updated['streak'] as int,
            nextDay: updated['currentDay'] as int,
            onContinue: () => Navigator.pop(context),
          ),
        );
      }
    }
  }

  // Called when user taps "START AGAIN" on completion screen
  Future<void> _restart() async {
    setState(() => _isBusy = true);
    await _service.resetChallenge(widget.definition.id);
    final challenge = await _service.getChallengeById(widget.definition.id);
    final tasks = challenge != null
        ? await _service.getTodayTasks(widget.definition.id, 1)
        : <TaskModel>[];
    if (mounted) {
      setState(() {
        _challenge = challenge;
        _tasks = tasks;
        _streakBroken = false;
        _isBusy = false;
      });
    }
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

    // ── State 1: Not yet enrolled ────────────────────────────
    if (_challenge == null) {
      return _NotStartedView(
        definition: widget.definition,
        isBusy: _isBusy,
        onStart: _enroll,
      );
    }

    // ── State 3: All 15 days complete ────────────────────────
    if ((_challenge!['isChallengeCompleted'] as int) == 1) {
      return _CompletionView(
        definition: widget.definition,
        isBusy: _isBusy,
        onGoHome: () =>
            Navigator.of(context).popUntil((route) => route.isFirst),
        onStartAgain: _restart,
      );
    }

    // ── State 2: In progress ─────────────────────────────────
    return _InProgressView(
      definition: widget.definition,
      challenge: _challenge!,
      tasks: _tasks,
      streakBroken: _streakBroken,
      isBusy: _isBusy,
      onBack: () => Navigator.pop(context),
      onTaskToggle: _onTaskToggle,
      onCompleteDay: _completeDay,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// STATE 1 — NOT STARTED
// ─────────────────────────────────────────────────────────────────────────────

class _NotStartedView extends StatelessWidget {
  final ChallengeDefinition definition;
  final bool isBusy;
  final VoidCallback onStart;

  const _NotStartedView({
    required this.definition,
    required this.isBusy,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    final diffColor = _difficultyColor(definition.difficulty);

    return Scaffold(
      backgroundColor: const Color(0xFF06070A),
      body: CustomScrollView(
        slivers: [
          // Hero image
          SliverAppBar(
            expandedHeight: 230,
            pinned: true,
            backgroundColor: const Color(0xFF06070A),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(definition.imagePath, fit: BoxFit.cover),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.15),
                          const Color(0xFF06070A),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 48),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badges row
                  Row(
                    children: [
                      _Badge(
                        label: definition.difficulty.toUpperCase(),
                        color: diffColor,
                      ),
                      const SizedBox(width: 8),
                      _Badge(
                        label: '15 DAYS',
                        color: const Color(0xFFE7C44D),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Title
                  Text(
                    definition.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Description
                  Text(
                    definition.description,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 14,
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Info chips
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: const [
                      _InfoChip(
                          icon: Icons.calendar_today_outlined,
                          label: '15 Days'),
                      _InfoChip(
                          icon: Icons.trending_up,
                          label: 'Gets harder daily'),
                      _InfoChip(
                          icon: Icons.local_fire_department_outlined,
                          label: 'Streak system'),
                      _InfoChip(
                          icon: Icons.emoji_events_outlined,
                          label: 'Completion reward'),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // Preview header
                  const Text(
                    'CHALLENGE PREVIEW',
                    style: TextStyle(
                      color: Color(0xFFE7C44D),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // First 3 days preview
                  for (int day in [1, 2, 3])
                    _DayPreviewCard(
                      day: day,
                      tasks: definition.tasksForDay(day),
                    ),

                  Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 28),
                    child: Center(
                      child: Text(
                        '+ ${definition.totalDays - 3} more days of increasing challenge…',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.28),
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),

                  // START button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE7C44D),
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                      onPressed: isBusy ? null : onStart,
                      child: isBusy
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                color: Colors.black,
                                strokeWidth: 2.5,
                              ),
                            )
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.play_arrow_rounded, size: 24),
                                SizedBox(width: 8),
                                Text(
                                  'START CHALLENGE',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.13),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.45)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white30, size: 13),
        const SizedBox(width: 5),
        Text(label,
            style: const TextStyle(color: Colors.white30, fontSize: 11.5)),
      ],
    );
  }
}

class _DayPreviewCard extends StatelessWidget {
  final int day;
  final List<DayTask> tasks;
  const _DayPreviewCard({required this.day, required this.tasks});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF111215),
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'DAY $day',
            style: const TextStyle(
              color: Color(0xFFE7C44D),
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 7),
          for (final t in tasks)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• ',
                      style:
                          TextStyle(color: Colors.white38, fontSize: 13)),
                  Expanded(
                    child: Text(
                      t.title,
                      style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 12.5,
                          height: 1.4),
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

// ─────────────────────────────────────────────────────────────────────────────
// STATE 2 — IN PROGRESS
// ─────────────────────────────────────────────────────────────────────────────

class _InProgressView extends StatelessWidget {
  final ChallengeDefinition definition;
  final Map<String, dynamic> challenge;
  final List<TaskModel> tasks;
  final bool streakBroken;
  final bool isBusy;
  final VoidCallback onBack;
  final Future<void> Function(TaskModel) onTaskToggle;
  final Future<void> Function() onCompleteDay;

  const _InProgressView({
    required this.definition,
    required this.challenge,
    required this.tasks,
    required this.streakBroken,
    required this.isBusy,
    required this.onBack,
    required this.onTaskToggle,
    required this.onCompleteDay,
  });

  @override
  Widget build(BuildContext context) {
    final currentDay = challenge['currentDay'] as int;
    final totalDays = challenge['totalDays'] as int;
    final streak = challenge['streak'] as int;
    final isCompletedToday = (challenge['isCompletedToday'] as int) == 1;
    final completedDays = currentDay - 1;
    final progress = completedDays / totalDays;
    final allTasksDone = tasks.every((t) => t.isCompleted);

    return Scaffold(
      backgroundColor: const Color(0xFF06070A),
      body: CustomScrollView(
        slivers: [
          // Hero image app bar
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: const Color(0xFF06070A),
            leading: IconButton(
              icon:
                  const Icon(Icons.arrow_back_ios, color: Colors.white),
              onPressed: onBack,
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(definition.imagePath, fit: BoxFit.cover),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          const Color(0xFF06070A).withOpacity(0.75),
                          const Color(0xFF06070A),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 48),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Streak broken warning banner
                  if (streakBroken)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 18),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF44336).withOpacity(0.09),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color:
                                const Color(0xFFF44336).withOpacity(0.38)),
                      ),
                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.warning_amber_rounded,
                              color: Color(0xFFF44336), size: 20),
                          SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Streak Lost!',
                                  style: TextStyle(
                                    color: Color(0xFFF44336),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                SizedBox(height: 3),
                                Text(
                                  'You missed a day. Your streak has been reset. '
                                  'Don\'t give up — start fresh from Day 1!',
                                  style: TextStyle(
                                      color: Colors.white54,
                                      fontSize: 11.5,
                                      height: 1.45),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Title
                  Text(
                    definition.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Stats row
                  Row(
                    children: [
                      Expanded(
                        child: _StatBox(
                          icon: Icons.local_fire_department_rounded,
                          iconColor: const Color(0xFFFF6B35),
                          label: 'STREAK',
                          value: '$streak ${streak == 1 ? 'Day' : 'Days'}',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatBox(
                          icon: Icons.calendar_today_outlined,
                          iconColor: const Color(0xFFE7C44D),
                          label: 'PROGRESS',
                          value: 'Day $currentDay / $totalDays',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Progress bar
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 8,
                            backgroundColor: Colors.white10,
                            valueColor: const AlwaysStoppedAnimation(
                                Color(0xFFE7C44D)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${(progress * 100).toInt()}%',
                        style: const TextStyle(
                          color: Color(0xFFE7C44D),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // Tasks header
                  Row(
                    children: [
                      const Text(
                        "TODAY'S TASKS",
                        style: TextStyle(
                          color: Color(0xFFE7C44D),
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.3,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 9, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'DAY $currentDay',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.45),
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Task list
                  for (final task in tasks)
                    _TaskItem(
                      task: task,
                      onToggle: isCompletedToday
                          ? null
                          : () => onTaskToggle(task),
                    ),

                  const SizedBox(height: 24),

                  // Bottom action area
                  if (isCompletedToday)
                    _AlreadyDoneCard()
                  else
                    _CompleteDayButton(
                      currentDay: currentDay,
                      allTasksDone: allTasksDone,
                      isBusy: isBusy,
                      onPressed: onCompleteDay,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  const _StatBox(
      {required this.icon,
      required this.iconColor,
      required this.label,
      required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF111215),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(
                      color: Colors.white38,
                      fontSize: 9,
                      letterSpacing: 1)),
              const SizedBox(height: 2),
              Text(value,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }
}

class _TaskItem extends StatelessWidget {
  final TaskModel task;
  final VoidCallback? onToggle;
  const _TaskItem({required this.task, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final done = task.isCompleted;
    return GestureDetector(
      onTap: onToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: done
              ? const Color(0xFFE7C44D).withOpacity(0.07)
              : const Color(0xFF111215),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: done
                ? const Color(0xFFE7C44D).withOpacity(0.3)
                : Colors.white.withOpacity(0.06),
          ),
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done
                    ? const Color(0xFFE7C44D)
                    : Colors.transparent,
                border: Border.all(
                  color: done
                      ? const Color(0xFFE7C44D)
                      : Colors.white38,
                  width: 2,
                ),
              ),
              child: done
                  ? const Icon(Icons.check,
                      size: 14, color: Colors.black)
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                task.taskTitle,
                style: TextStyle(
                  color: done ? Colors.white38 : Colors.white,
                  fontSize: 13.5,
                  height: 1.4,
                  decoration: done
                      ? TextDecoration.lineThrough
                      : null,
                  decorationColor: Colors.white38,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AlreadyDoneCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.07),
        borderRadius: BorderRadius.circular(14),
        border:
            Border.all(color: Colors.green.withOpacity(0.28)),
      ),
      child: const Column(
        children: [
          Icon(Icons.check_circle_outline,
              color: Colors.green, size: 34),
          SizedBox(height: 8),
          Text(
            'Day Complete!',
            style: TextStyle(
              color: Colors.green,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Come back tomorrow to keep your streak alive.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white38, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _CompleteDayButton extends StatelessWidget {
  final int currentDay;
  final bool allTasksDone;
  final bool isBusy;
  final Future<void> Function() onPressed;

  const _CompleteDayButton({
    required this.currentDay,
    required this.allTasksDone,
    required this.isBusy,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: allTasksDone
              ? const Color(0xFFE7C44D)
              : const Color(0xFF1A1A1E),
          foregroundColor:
              allTasksDone ? Colors.black : Colors.white30,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
          elevation: 0,
        ),
        onPressed:
            (isBusy || !allTasksDone) ? null : () => onPressed(),
        child: isBusy
            ? SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: allTasksDone
                      ? Colors.black
                      : Colors.white38,
                  strokeWidth: 2.5,
                ),
              )
            : Text(
                allTasksDone
                    ? 'COMPLETE DAY $currentDay'
                    : 'COMPLETE ALL TASKS FIRST',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
              ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// STATE 3 — CHALLENGE COMPLETE
// ─────────────────────────────────────────────────────────────────────────────

class _CompletionView extends StatelessWidget {
  final ChallengeDefinition definition;
  final bool isBusy;
  final VoidCallback onGoHome;
  final Future<void> Function() onStartAgain;

  const _CompletionView({
    required this.definition,
    required this.isBusy,
    required this.onGoHome,
    required this.onStartAgain,
  });

  @override
  Widget build(BuildContext context) {
    final quote = _completionQuotes[definition.id] ??
        'Alhamdulillah! You have completed the challenge. May Allah accept it from you and keep you steadfast.';

    return Scaffold(
      backgroundColor: const Color(0xFF06070A),
      body: SafeArea(
        child: SingleChildScrollView(
          padding:
              const EdgeInsets.fromLTRB(24, 24, 24, 48),
          child: Column(
            children: [
              // Trophy glow
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFE7C44D)
                              .withOpacity(0.28),
                          blurRadius: 70,
                          spreadRadius: 20,
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.military_tech_rounded,
                    color: Color(0xFFE7C44D),
                    size: 96,
                  ),
                ],
              ),

              const SizedBox(height: 6),

              // Stars
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  5,
                  (_) => const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 3),
                    child: Icon(Icons.star_rounded,
                        color: Color(0xFFE7C44D), size: 22),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              Text(
                'MASHA ALLAH!',
                style: TextStyle(
                  color: const Color(0xFFE7C44D).withOpacity(0.7),
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2.5,
                ),
              ),
              const SizedBox(height: 8),

              const Text(
                'CHALLENGE\nCOMPLETE',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 38,
                  fontWeight: FontWeight.w900,
                  height: 1.0,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 12),

              Text(
                definition.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFFE7C44D),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),

              // Completed badge
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: Colors.green.withOpacity(0.38)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle,
                        color: Colors.green, size: 15),
                    SizedBox(width: 7),
                    Text(
                      '15 of 15 Days Completed',
                      style: TextStyle(
                        color: Colors.green,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Divider with icon
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 1,
                      color: const Color(0xFFE7C44D)
                          .withOpacity(0.18),
                    ),
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12),
                    child: Icon(
                      Icons.auto_awesome,
                      color: const Color(0xFFE7C44D)
                          .withOpacity(0.45),
                      size: 14,
                    ),
                  ),
                  Expanded(
                    child: Container(
                      height: 1,
                      color: const Color(0xFFE7C44D)
                          .withOpacity(0.18),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // Motivational quote card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF111215),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: const Color(0xFFE7C44D)
                          .withOpacity(0.14)),
                ),
                child: Text(
                  quote,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13.5,
                    height: 1.65,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // GO TO HOME button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE7C44D),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  onPressed: onGoHome,
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.home_rounded, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'GO TO HOME',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // START AGAIN button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white60,
                    side: BorderSide(
                        color: Colors.white.withOpacity(0.18)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed:
                      isBusy ? null : () => onStartAgain(),
                  child: isBusy
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white38,
                            strokeWidth: 2.5,
                          ),
                        )
                      : const Row(
                          mainAxisAlignment:
                              MainAxisAlignment.center,
                          children: [
                            Icon(Icons.refresh_rounded,
                                size: 19),
                            SizedBox(width: 8),
                            Text(
                              'START AGAIN',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// DAY COMPLETE DIALOG
// ─────────────────────────────────────────────────────────────────────────────

class _DayCompleteDialog extends StatelessWidget {
  final int dayCompleted;
  final int streak;
  final int nextDay;
  final VoidCallback onContinue;

  const _DayCompleteDialog({
    required this.dayCompleted,
    required this.streak,
    required this.nextDay,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF111215),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle_rounded,
                color: Color(0xFFE7C44D), size: 58),
            const SizedBox(height: 10),
            const Text(
              'MABROOK!',
              style: TextStyle(
                color: Color(0xFFE7C44D),
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 2.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Day $dayCompleted Complete!',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),

            // Streak badge
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFFF6B35).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: const Color(0xFFFF6B35)
                        .withOpacity(0.35)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.local_fire_department,
                      color: Color(0xFFFF6B35), size: 16),
                  const SizedBox(width: 5),
                  Text(
                    '$streak ${streak == 1 ? 'Day' : 'Days'} Streak',
                    style: const TextStyle(
                      color: Color(0xFFFF6B35),
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),
            Text(
              'Come back tomorrow for Day $nextDay.\nKeep the streak alive!',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Colors.white38,
                  fontSize: 12.5,
                  height: 1.5),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE7C44D),
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                onPressed: onContinue,
                child: const Text(
                  'CONTINUE',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}