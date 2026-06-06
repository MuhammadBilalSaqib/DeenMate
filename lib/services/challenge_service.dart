import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../helpers/db_helper.dart';
import '../models/challenge_model.dart';
import '../models/task_model.dart';

class ChallengeService {
  final DbHelper _db = DbHelper.instance;

  // ── Enroll (user explicitly taps Start) ──────────────────

  Future<void> enrollChallenge(int challengeId) async {
    final existing = await _db.getChallenge(challengeId);
    if (existing != null) return;

    final definition = allChallenges.firstWhere((c) => c.id == challengeId);

    await _db.insertChallenge({
      'challengeId': challengeId,
      'challengeName': definition.name,
      'currentDay': 1,
      'totalDays': definition.totalDays,
      'streak': 0,
      'lastCompletedDate': null,
      'isCompletedToday': 0,
      'isChallengeCompleted': 0,
      'activeChallengeIndex': 0,
      'needsSync': 1,
    });

    for (final entry in definition.tasksByDay.entries) {
      for (final task in entry.value) {
        await _db.insertTask({
          'challengeId': challengeId,
          'dayNumber': entry.key,
          'taskTitle': task.title,
          'taskDescription': task.description,
          'isCompleted': 0,
        });
      }
    }
  }

  // ── Init (kept for legacy/progress screen use only) ──────

  Future<void> initializeChallenges() async {
    for (final challenge in allChallenges) {
      final existing = await _db.getChallenge(challenge.id);
      if (existing == null) continue; // don't auto-enroll

      final tasksExist = await _db.tasksExistForChallenge(challenge.id);
      if (!tasksExist) {
        for (final entry in challenge.tasksByDay.entries) {
          for (final task in entry.value) {
            await _db.insertTask({
              'challengeId': challenge.id,
              'dayNumber': entry.key,
              'taskTitle': task.title,
              'taskDescription': task.description,
              'isCompleted': 0,
            });
          }
        }
      }
    }
  }

  // ── Read ─────────────────────────────────────────────────

  Future<Map<String, dynamic>?> getChallengeById(int challengeId) async {
    return await _db.getChallenge(challengeId);
  }

  Future<List<Map<String, dynamic>>> getAllEnrolledChallenges() async {
    return await _db.getAllChallenges();
  }

  Future<Map<String, dynamic>?> getCurrentChallenge() async {
    final all = await _db.getAllChallenges();
    for (final c in all) {
      if ((c['isChallengeCompleted'] as int) == 0) return c;
    }
    return null;
  }

  Future<List<TaskModel>> getTodayTasks(int challengeId, int dayNumber) async {
    final rows = await _db.getTodayTasks(challengeId, dayNumber);
    return rows.map(TaskModel.fromMap).toList();
  }

  // ── Task Toggle ──────────────────────────────────────────

  Future<void> toggleTask(int taskId, bool isCompleted) async {
    await _db.updateTaskCompletion(taskId, isCompleted);
  }

  // ── Streak / Reset Logic ─────────────────────────────────
  // Returns true if streak was broken (progress reset due to missed day)

  Future<bool> checkAndResetIfMissed(int challengeId) async {
    final challenge = await _db.getChallenge(challengeId);
    if (challenge == null) return false;
    if ((challenge['isChallengeCompleted'] as int) == 1) return false;

    final lastDateStr = challenge['lastCompletedDate'] as String?;
    if (lastDateStr == null) return false;

    final lastDate = DateTime.parse(lastDateStr);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = today.difference(lastDate).inDays;

    if (diff >= 2) {
      await _db.resetChallengeProgress(challengeId);
      return true; // streak was broken
    } else if (diff == 1) {
      await _db.updateChallenge(challengeId, {'isCompletedToday': 0});
    }
    return false;
  }

  // ── Complete ─────────────────────────────────────────────

  Future<Map<String, dynamic>> completeToday(int challengeId) async {
    final challenge = await _db.getChallenge(challengeId);
    if (challenge == null) throw Exception('Challenge $challengeId not found');

    if ((challenge['isCompletedToday'] as int) == 1) return challenge;

    final now = DateTime.now();
    final todayStr = DateTime(now.year, now.month, now.day).toIso8601String();

    final currentDay = challenge['currentDay'] as int;
    final totalDays = challenge['totalDays'] as int;

    await _db.markDayTasksComplete(challengeId, currentDay);

    final nextDay = currentDay + 1;
    final isAllDone = nextDay > totalDays;

    await _db.updateChallenge(challengeId, {
      'currentDay': isAllDone ? totalDays : nextDay,
      'streak': (challenge['streak'] as int) + 1,
      'lastCompletedDate': todayStr,
      'isCompletedToday': 1,
      'isChallengeCompleted': isAllDone ? 1 : 0,
      'needsSync': 1,
    });

    _syncInBackground();

    return (await _db.getChallenge(challengeId))!;
  }

  Future<Map<String, dynamic>> resetChallenge(int challengeId) async {
    await _db.resetChallengeProgress(challengeId);
    return (await _db.getChallenge(challengeId))!;
  }

  Future<void> moveToNextChallenge(int currentChallengeId) async {
    if (currentChallengeId >= 6) return;
    final nextId = currentChallengeId + 1;
    await _db.updateChallenge(nextId, {'activeChallengeIndex': nextId});
  }

  // ── Firebase Sync ─────────────────────────────────────────

  Future<void> syncToFirebase(String uid) async {
    try {
      final all = await _db.getAllChallenges();
      final unsynced = all.where((c) => (c['needsSync'] as int) == 1).toList();
      if (unsynced.isEmpty) return;

      final batch = FirebaseFirestore.instance.batch();
      for (final c in unsynced) {
        final ref = FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .collection('challenges')
            .doc((c['challengeId'] as int).toString());
        batch.set(ref, {...c, 'syncedAt': FieldValue.serverTimestamp()});
      }
      await batch.commit();

      for (final c in unsynced) {
        await _db.markSynced(c['challengeId'] as int);
      }
    } catch (_) {}
  }

  void _syncInBackground() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) syncToFirebase(uid);
  }
}