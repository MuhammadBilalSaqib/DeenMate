import '../../models/challenge_model.dart';
import '../../services/challenge_service.dart';
import '../../models/task_model.dart';

class ChallengeRepository {
  final ChallengeService _service = ChallengeService();

  /// Initialize all challenges in local DB
  Future<void> initializeChallenges() async {
    await _service.initializeChallenges();
  }

  /// Get challenge by ID
  Future<Map<String, dynamic>?> getChallengeById(int challengeId) async {
    return await _service.getChallengeById(challengeId);
  }

  /// Get current active challenge
  Future<Map<String, dynamic>?> getCurrentChallenge() async {
    return await _service.getCurrentChallenge();
  }

  /// Get today's tasks for a challenge
  Future<List<TaskModel>> getTodayTasks(int challengeId, int dayNumber) async {
    return await _service.getTodayTasks(challengeId, dayNumber);
  }

  /// Complete today's challenge
  Future<Map<String, dynamic>> completeToday(int challengeId) async {
    return await _service.completeToday(challengeId);
  }

  /// Check and reset if day was missed
  Future<void> checkAndResetIfMissed(int challengeId) async {
    await _service.checkAndResetIfMissed(challengeId);
  }

  /// Move to next challenge
  Future<void> moveToNextChallenge(int currentChallengeId) async {
    await _service.moveToNextChallenge(currentChallengeId);
  }

  /// Sync to Firebase
  Future<void> syncToFirebase(String uid) async {
    await _service.syncToFirebase(uid);
  }

  /// Get all challenge definitions
  List<ChallengeDefinition> getAllChallengeDefinitions() => allChallenges;
}
