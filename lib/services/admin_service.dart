import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminService {
  static final _db = FirebaseFirestore.instance;

  static Future<bool> checkIsAdmin() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return false;
    try {
      final doc = await _db.collection('users').doc(uid).get();
      return doc.data()?['isAdmin'] == true;
    } catch (_) {
      return false;
    }
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> usersStream() =>
      _db.collection('users').orderBy('joinedAt', descending: true).snapshots();

  static Stream<QuerySnapshot<Map<String, dynamic>>> customChallengesStream() =>
      _db.collection('admin_challenges').snapshots();

  static Future<void> addChallenge(Map<String, dynamic> data) {
    data['createdAt'] = FieldValue.serverTimestamp();
    data['createdBy'] = FirebaseAuth.instance.currentUser?.uid;
    return _db.collection('admin_challenges').add(data);
  }

  static Future<void> updateChallenge(String id, Map<String, dynamic> data) {
    data['updatedAt'] = FieldValue.serverTimestamp();
    return _db.collection('admin_challenges').doc(id).set(data);
  }

  static Future<void> deleteChallenge(String id) =>
      _db.collection('admin_challenges').doc(id).delete();

  static Future<void> toggleUserAdmin(String uid, bool makeAdmin) =>
      _db.collection('users').doc(uid).update({'isAdmin': makeAdmin});
}
