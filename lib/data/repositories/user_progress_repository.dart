import '../models/user_progress_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserProgressRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<UserProgressModel?> getUserProgress() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    try {
      final doc = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('progress')
          .doc('main')
          .get();

      if (doc.exists && doc.data() != null) {
        return UserProgressModel.fromFirestore(doc.data()!);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<void> updateProgress(UserProgressModel progress) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('progress')
        .doc('main')
        .set(progress.toMap(), SetOptions(merge: true));
  }

  Future<Map<String, double>> calculateMilestones() async {
    final user = _auth.currentUser;
    if (user == null) return {};

    try {
      final challengesDoc = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('challenges')
          .get();

      int totalCompleted = 0;

      for (var doc in challengesDoc.docs) {
        final data = doc.data();
        if (data['isChallengeCompleted'] == 1) {
          totalCompleted++;
        }
      }

      return {
        'Challenges Completed':
            totalCompleted / 6, // 6 total challenges
        'Prayer Consistency': 0.75, // This would need prayer tracking
        'Quran Reading': 0.6, // This would need Quran tracking
        'Sadaqah Count': 0.45, // This would need sadaqah tracking
      };
    } catch (e) {
      return {};
    }
  }

  List<String> getBadges(bool isUnlocked) {
    final allBadges = [
      'FAJR AWAKENING',
      'KIND SOUL',
      'QURAN LOVER',
      'THE GENEROUS',
      'HABIT BUILDER',
      'SUNNAH FOLLOWER',
    ];

    if (isUnlocked) {
      return allBadges.take(3).toList();
    }
    return allBadges.skip(3).toList();
  }
}
