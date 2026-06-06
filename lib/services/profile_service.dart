import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../helpers/db_helper.dart';

/// Handles user profile: SQLite-first storage with background Firebase sync.
class ProfileService {
  final DbHelper _db = DbHelper.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? get _uid => _auth.currentUser?.uid;

  // ── Load profile (SQLite-first) ───────────────────────────

  Future<Map<String, dynamic>?> loadProfile() async {
    final uid = _uid;
    if (uid == null) return null;

    final local = await _db.getUserProfile(uid);

    if (local == null) {
      // No local record — pull from Firebase and cache it
      return _fetchFromFirebaseAndCache(uid);
    }

    // Already have local data; refresh from Firebase in background
    _pullFromFirebaseBackground(uid);
    return local;
  }

  Future<Map<String, dynamic>?> _fetchFromFirebaseAndCache(
      String uid) async {
    try {
      final doc =
          await _firestore.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        final row = _toRow(uid, doc.data()!);
        await _db.upsertUserProfile(row);
        return _db.getUserProfile(uid);
      }
    } catch (_) {
      // Offline
    }
    await _createDefault(uid);
    return _db.getUserProfile(uid);
  }

  Future<void> _createDefault(String uid) async {
    final user = _auth.currentUser;
    await _db.upsertUserProfile({
      'uid': uid,
      'name': user?.displayName ?? 'User',
      'email': user?.email ?? '',
      'profileImageUrl': '',
      'joinedAt': DateTime.now().toIso8601String(),
      'prayerNotifications': 1,
      'challengeReminders': 1,
      'darkMode': 1,
      'needsSync': 1,
    });
  }

  void _pullFromFirebaseBackground(String uid) async {
    try {
      final doc =
          await _firestore.collection('users').doc(uid).get();
      if (!doc.exists || doc.data() == null) return;
      final d = doc.data()!;
      
      await _db.updateUserProfile(uid, {
        'name': d['name'] ?? '',
        'email': d['email'] ?? '',
        'profileImageUrl': d['profileImageUrl'] ?? '',
        'needsSync': 0,
      });
    } catch (_) {}
  }

  // ── Update name ───────────────────────────────────────────

  Future<void> updateName(String uid, String name) async {
    await _db.updateUserProfile(uid, {'name': name, 'needsSync': 1});
    _pushToFirebase(uid, {'name': name});
  }

  // ── Update a settings toggle ──────────────────────────────

  Future<void> updateSetting(
      String uid, String key, bool value) async {
    await _db.updateUserProfile(
        uid, {key: value ? 1 : 0, 'needsSync': 1});
    _pushToFirebase(uid, {key: value});
  }

  // ── Save profile image URL (after upload is done by UI) ───

  Future<void> updateProfileImageUrl(
      String uid, String url) async {
    await _db.updateUserProfile(
        uid, {'profileImageUrl': url, 'needsSync': 0});
    _pushToFirebase(uid, {'profileImageUrl': url});
  }

  // ── Push all pending changes ──────────────────────────────

  Future<void> syncPendingToFirebase() async {
    final uid = _uid;
    if (uid == null) return;
    final local = await _db.getUserProfile(uid);
    if (local == null || (local['needsSync'] as int) == 0) return;
    _pushToFirebase(uid, {
      'name': local['name'],
      'email': local['email'],
      'profileImageUrl': local['profileImageUrl'],
      'prayerNotifications':
          (local['prayerNotifications'] as int) == 1,
      'challengeReminders':
          (local['challengeReminders'] as int) == 1,
      'darkMode': (local['darkMode'] as int) == 1,
    });
  }

  void _pushToFirebase(
      String uid, Map<String, dynamic> data) async {
    try {
      await _firestore
          .collection('users')
          .doc(uid)
          .set(data, SetOptions(merge: true));
      await _db.updateUserProfile(uid, {'needsSync': 0});
    } catch (_) {
      // Offline — needsSync remains 1
    }
  }

  // ── Auth helpers ──────────────────────────────────────────

  Future<void> signOut() async => _auth.signOut();

  Future<void> sendPasswordReset() async {
    final email = _auth.currentUser?.email;
    if (email != null && email.isNotEmpty) {
      await _auth.sendPasswordResetEmail(email: email);
    }
  }

  // ── Convert Firestore map to SQLite row ───────────────────

  Map<String, dynamic> _toRow(String uid, Map<String, dynamic> d) {
    String joinedAt = '';
    if (d['joinedAt'] != null) {
      try {
        if (d['joinedAt'] is Timestamp) {
          joinedAt = (d['joinedAt'] as Timestamp).toDate().toIso8601String();
        } else {
          joinedAt = d['joinedAt'].toString();
        }
      } catch (_) {
        joinedAt = DateTime.now().toIso8601String();
      }
    }
    return {
      'uid': uid,
      'name': d['name'] ?? '',
      'email':
          d['email'] ?? _auth.currentUser?.email ?? '',
      'profileImageUrl': d['profileImageUrl'] ?? '',
      'joinedAt': joinedAt,
      'prayerNotifications':
          (d['prayerNotifications'] ?? true) ? 1 : 0,
      'challengeReminders':
          (d['challengeReminders'] ?? true) ? 1 : 0,
      'darkMode': (d['darkMode'] ?? true) ? 1 : 0,
      'needsSync': 0,
    };
  }
}
