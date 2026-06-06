import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final _db = FirebaseFirestore.instance;

  Future<void> createUserDocument({
    required String uid,
    required String name,
    required String email,
  }) async {
    await _db.collection('users').doc(uid).set({
      'uid': uid,
      'name': name,
      'email': email,
      'joinedAt': FieldValue.serverTimestamp(),
      'level': 'Level 1',
      'rank': 'Beginner',
      'dayStreak': 0,
      'totalPoints': 0,
      'profileImageUrl': '',
      'darkMode': true,
      'prayerNotifications': true,
      'challengeReminders': true,
    });
  }

  Future<Map<String, dynamic>?> getUserData(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    return doc.data();
  }
}
