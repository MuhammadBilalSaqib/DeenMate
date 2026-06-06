import 'package:flutter/material.dart';
import '../../services/challenge_service.dart';
import '../../models/challenge_model.dart';
import '../../models/task_model.dart';

class ChallengeProgressScreen extends StatefulWidget {
  const ChallengeProgressScreen({super.key});

  @override
  State<ChallengeProgressScreen> createState() =>
      _ChallengeProgressScreenState();
}

class _ChallengeProgressScreenState extends State<ChallengeProgressScreen> {
  final _service = ChallengeService();

  Map<String, dynamic>? _challenge;
  List<TaskModel> _tasks = [];
  bool _isLoading = true;
  bool _showCongrats = false;
  bool _allComplete = false;
  Key _contentKey = UniqueKey();

  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final challenge = await _service.getCurrentChallenge();

      if (challenge == null) {
        setState(() {
          _allComplete = true;
          _isLoading = false;
        });
        return;
      }

      final id = challenge['challengeId'] as int;
      await _service.checkAndResetIfMissed(id);

      final updated = await _service.getCurrentChallenge();
      if (updated == null) {
        setState(() {
          _allComplete = true;
          _isLoading = false;
        });
        return;
      }

      final tasks = await _service.getTodayTasks(
        updated['challengeId'] as int,
        updated['currentDay'] as int,
      );

      setState(() {
        _challenge = updated;
        _tasks = tasks;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _completeDay() async {
    if (_challenge == null) return;

    final id = _challenge!['challengeId'] as int;
    final updated = await _service.completeToday(id);

    final isChallengeDone = (updated['isChallengeCompleted'] as int) == 1;

    if (isChallengeDone) {
      // Show congrats overlay, then move to next challenge
      setState(() {
        _challenge = updated;
        _showCongrats = true;
      });

      await Future.delayed(const Duration(seconds: 2));

      await _service.moveToNextChallenge(id);

      setState(() {
        _showCongrats = false;
        _contentKey = UniqueKey(); // triggers AnimatedSwitcher
      });

      await _load();
    } else {
      // Just moved to next day — refresh tasks
      final newTasks = await _service.getTodayTasks(
        id,
        updated['currentDay'] as int,
      );

      setState(() {
        _challenge = updated;
        _tasks = newTasks;
        _contentKey = UniqueKey();
      });
    }
  }

  // ── Build ─────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF06070A),
      body: SafeArea(
        child: Stack(
          children: [
            if (_isLoading)
              const Center(
                child: CircularProgressIndicator(color: Color(0xFFE7C44D)),
              )
            else if (_errorMessage != null)
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error, color: Colors.red, size: 48),
                    const SizedBox(height: 16),
                    Text(
                      'Error: $_errorMessage',
                      style: const TextStyle(color: Colors.white),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _load,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              )
            else if (_allComplete)
              _buildAllCompleteView()
            else
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: _buildContent(_contentKey),
              ),

            if (_showCongrats) _buildCongratsOverlay(),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(Key key) {
    if (_challenge == null) return const SizedBox.shrink();

    final id = _challenge!['challengeId'] as int;
    final def = allChallenges.firstWhere((c) => c.id == id);
    final currentDay = _challenge!['currentDay'] as int;
    final totalDays = _challenge!['totalDays'] as int;
    final streak = _challenge!['streak'] as int;
    final isCompletedToday = (_challenge!['isCompletedToday'] as int) == 1;
    final progress = currentDay / totalDays;

    return SingleChildScrollView(
      key: key,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 90),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _topBar(context),
          const SizedBox(height: 18),
          _difficultyBadge(def.difficulty),
          const SizedBox(height: 10),
          _inspirationCard(def.description),
          const SizedBox(height: 14),
          _streakCard(streak),
          const SizedBox(height: 14),
          _progressCard(def.name, currentDay, totalDays, progress),
          const SizedBox(height: 18),
          _tasksSection(currentDay, _tasks),
          const SizedBox(height: 18),
          _completeButton(isCompletedToday),
        ],
      ),
    );
  }

  // ── Widgets ───────────────────────────────────────────────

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

  Widget _difficultyBadge(String difficulty) {
    final colors = {
      'Easy': const Color(0xFF2E7D32),
      'Easy-Medium': const Color(0xFF1565C0),
      'Medium': const Color(0xFF6A1B9A),
      'Medium-Hard': const Color(0xFFE65100),
      'Hard': const Color(0xFFB71C1C),
      'Hardest': const Color(0xFF212121),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colors[difficulty] ?? const Color(0xFF333333),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        difficulty.toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 8,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _inspirationCard(String quote) {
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
            quote,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  Widget _streakCard(int streak) {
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
            '$streak',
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

  Widget _progressCard(
      String name, int currentDay, int totalDays, double progress) {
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
            name,
            style: const TextStyle(
              color: Color(0xFFE7C44D),
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Day $currentDay of $totalDays',
            style: const TextStyle(color: Colors.white60, fontSize: 10),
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

  Widget _tasksSection(int currentDay, List<TaskModel> tasks) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Today's Tasks",
              style: TextStyle(color: Colors.white, fontSize: 12),
            ),
            Text(
              'DAY $currentDay',
              style: const TextStyle(color: Colors.white38, fontSize: 9),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (tasks.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'No tasks found for today.',
              style: TextStyle(color: Colors.white38, fontSize: 11),
            ),
          )
        else
          ...tasks.map((task) => _taskTile(task)),
      ],
    );
  }

  Widget _taskTile(TaskModel task) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: task.isCompleted
            ? const Color(0xFFFFF7DD)
            : const Color(0xFF151619),
        borderRadius: BorderRadius.circular(10),
        border: task.isCompleted
            ? Border.all(color: const Color(0xFFE7C44D))
            : null,
      ),
      child: Row(
        children: [
          Icon(
            task.isCompleted ? Icons.check_circle : Icons.circle_outlined,
            color: task.isCompleted ? const Color(0xFFE7C44D) : Colors.white30,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.taskTitle,
                  style: TextStyle(
                    color: task.isCompleted ? Colors.black : Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  task.taskDescription,
                  style: TextStyle(
                    color: task.isCompleted ? Colors.black54 : Colors.white30,
                    fontSize: 8.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _completeButton(bool isCompletedToday) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: isCompletedToday
              ? const Color(0xFF2B2B2B)
              : const Color(0xFFE7C44D),
          foregroundColor:
              isCompletedToday ? Colors.white54 : Colors.black,
          elevation: 0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: isCompletedToday ? null : _completeDay,
        child: Text(
          isCompletedToday ? 'COMPLETED TODAY ✓' : 'COMPLETE TODAY',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }

  // ── Overlays / Special Views ──────────────────────────────

  Widget _buildCongratsOverlay() {
    final id = _challenge?['challengeId'] as int? ?? 0;
    final def = id > 0
        ? allChallenges.firstWhere((c) => c.id == id)
        : null;

    return Container(
      color: Colors.black.withOpacity(0.80),
      alignment: Alignment.center,
      child: Container(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: const Color(0xFFEDEBE6),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.emoji_events, color: Color(0xFFE7C44D), size: 56),
            const SizedBox(height: 14),
            const Text(
              'Masha\'Allah!',
              style: TextStyle(
                color: Colors.black,
                fontSize: 26,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              def != null
                  ? 'You completed the ${def.name} challenge!\nNext challenge unlocking...'
                  : 'Challenge complete!\nNext challenge unlocking...',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAllCompleteView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 90),
      child: Column(
        children: [
          _topBar(context),
          const SizedBox(height: 40),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: const Color(0xFFEDEBE6),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                const Icon(Icons.workspace_premium,
                    color: Color(0xFFE7C44D), size: 64),
                const SizedBox(height: 16),
                const Text(
                  'All Challenges Complete!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'You have completed all 6 DeenMate challenges.\nMay Allah accept your efforts and keep you consistent.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE7C44D),
                      foregroundColor: Colors.black,
                      elevation: 0,
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      'BACK TO HOME',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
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