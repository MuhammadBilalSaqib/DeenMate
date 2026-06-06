import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:firebase_auth/firebase_auth.dart';

class DbHelper {
  static final DbHelper instance = DbHelper._init();
  static Database? _database;

  // In-memory storage for Web support (now keyed by UID)
  final Map<String, List<Map<String, dynamic>>> _webDb = {
    'user_challenges': [],
    'daily_tasks': [],
    'user_profile': [],
  };
  int _webIdCounter = 1;

  DbHelper._init();

  String? get _currentUid => FirebaseAuth.instance.currentUser?.uid;

  Future<Database?> get database async {
    if (kIsWeb) return null;
    if (_database != null) return _database!;
    _database = await _initDB('deenmate_v4.db'); // Incremented version name to force migration
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE user_challenges (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        uid TEXT NOT NULL,
        challengeId INTEGER NOT NULL,
        challengeName TEXT NOT NULL,
        currentDay INTEGER NOT NULL DEFAULT 1,
        totalDays INTEGER NOT NULL,
        streak INTEGER NOT NULL DEFAULT 0,
        lastCompletedDate TEXT,
        isCompletedToday INTEGER NOT NULL DEFAULT 0,
        isChallengeCompleted INTEGER NOT NULL DEFAULT 0,
        activeChallengeIndex INTEGER NOT NULL DEFAULT 0,
        needsSync INTEGER NOT NULL DEFAULT 0,
        UNIQUE(uid, challengeId)
      )
    ''');

    await db.execute('''
      CREATE TABLE daily_tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        uid TEXT NOT NULL,
        challengeId INTEGER NOT NULL,
        dayNumber INTEGER NOT NULL,
        taskTitle TEXT NOT NULL,
        taskDescription TEXT NOT NULL,
        isCompleted INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE user_profile (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        uid TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL DEFAULT '',
        email TEXT NOT NULL DEFAULT '',
        profileImageUrl TEXT DEFAULT '',
        joinedAt TEXT DEFAULT '',
        prayerNotifications INTEGER NOT NULL DEFAULT 1,
        challengeReminders INTEGER NOT NULL DEFAULT 1,
        darkMode INTEGER NOT NULL DEFAULT 1,
        needsSync INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  // ── Challenge methods ─────────────────────────────────────

  Future<void> insertChallenge(Map<String, dynamic> data) async {
    final uid = _currentUid;
    if (uid == null) return;

    final row = {...data, 'uid': uid};

    if (kIsWeb) {
      _webDb['user_challenges']?.removeWhere((c) => c['uid'] == uid && c['challengeId'] == data['challengeId']);
      _webDb['user_challenges']?.add(row);
      return;
    }
    final db = await database;
    await db?.insert('user_challenges', row, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateChallenge(int challengeId, Map<String, dynamic> data) async {
    final uid = _currentUid;
    if (uid == null) return;

    if (kIsWeb) {
      final list = _webDb['user_challenges']!;
      final idx = list.indexWhere((c) => c['uid'] == uid && c['challengeId'] == challengeId);
      if (idx != -1) list[idx] = {...list[idx], ...data};
      return;
    }
    final db = await database;
    await db?.update('user_challenges', data,
        where: 'uid = ? AND challengeId = ?', whereArgs: [uid, challengeId]);
  }

  Future<Map<String, dynamic>?> getChallenge(int challengeId) async {
    final uid = _currentUid;
    if (uid == null) return null;

    if (kIsWeb) {
      final results = _webDb['user_challenges']!.where((c) => c['uid'] == uid && c['challengeId'] == challengeId);
      return results.isEmpty ? null : results.first;
    }
    final db = await database;
    final result = await db?.query('user_challenges',
        where: 'uid = ? AND challengeId = ?', whereArgs: [uid, challengeId]);
    return (result?.isEmpty ?? true) ? null : result!.first;
  }

  Future<List<Map<String, dynamic>>> getAllChallenges() async {
    final uid = _currentUid;
    if (uid == null) return [];

    if (kIsWeb) return _webDb['user_challenges']!.where((c) => c['uid'] == uid).toList();
    final db = await database;
    return await db?.query('user_challenges', 
        where: 'uid = ?', whereArgs: [uid], orderBy: 'challengeId ASC') ?? [];
  }

  Future<void> insertTask(Map<String, dynamic> data) async {
    final uid = _currentUid;
    if (uid == null) return;

    final row = {...data, 'uid': uid};

    if (kIsWeb) {
      final taskWithId = Map<String, dynamic>.from(row);
      taskWithId['id'] = _webIdCounter++;
      _webDb['daily_tasks']?.add(taskWithId);
      return;
    }
    final db = await database;
    await db?.insert('daily_tasks', row, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<List<Map<String, dynamic>>> getTodayTasks(int challengeId, int dayNumber) async {
    final uid = _currentUid;
    if (uid == null) return [];

    if (kIsWeb) {
      return _webDb['daily_tasks']!
          .where((t) => t['uid'] == uid && t['challengeId'] == challengeId && t['dayNumber'] == dayNumber)
          .toList();
    }
    final db = await database;
    return await db?.query('daily_tasks',
        where: 'uid = ? AND challengeId = ? AND dayNumber = ?',
        whereArgs: [uid, challengeId, dayNumber]) ?? [];
  }

  Future<void> markDayTasksComplete(int challengeId, int dayNumber) async {
    final uid = _currentUid;
    if (uid == null) return;

    if (kIsWeb) {
      final list = _webDb['daily_tasks']!;
      for (var i = 0; i < list.length; i++) {
        if (list[i]['uid'] == uid && list[i]['challengeId'] == challengeId && list[i]['dayNumber'] == dayNumber) {
          list[i] = {...list[i], 'isCompleted': 1};
        }
      }
      return;
    }
    final db = await database;
    await db?.update('daily_tasks', {'isCompleted': 1},
        where: 'uid = ? AND challengeId = ? AND dayNumber = ?',
        whereArgs: [uid, challengeId, dayNumber]);
  }

  Future<void> updateTaskCompletion(int taskId, bool isCompleted) async {
    final uid = _currentUid;
    if (uid == null) return;

    if (kIsWeb) {
      final list = _webDb['daily_tasks']!;
      final idx = list.indexWhere((t) => t['id'] == taskId && t['uid'] == uid);
      if (idx != -1) list[idx] = {...list[idx], 'isCompleted': isCompleted ? 1 : 0};
      return;
    }
    final db = await database;
    await db?.update('daily_tasks', {'isCompleted': isCompleted ? 1 : 0},
        where: 'id = ? AND uid = ?', whereArgs: [taskId, uid]);
  }

  Future<bool> tasksExistForChallenge(int challengeId) async {
    final uid = _currentUid;
    if (uid == null) return false;

    if (kIsWeb) return _webDb['daily_tasks']!.any((t) => t['uid'] == uid && t['challengeId'] == challengeId);
    final db = await database;
    final result = await db?.query('daily_tasks',
        where: 'uid = ? AND challengeId = ?', whereArgs: [uid, challengeId], limit: 1);
    return result?.isNotEmpty ?? false;
  }

  Future<void> resetChallengeProgress(int challengeId) async {
    final uid = _currentUid;
    if (uid == null) return;

    await updateChallenge(challengeId, {
      'currentDay': 1,
      'streak': 0,
      'lastCompletedDate': null,
      'isCompletedToday': 0,
      'isChallengeCompleted': 0,
      'needsSync': 1,
    });

    if (kIsWeb) {
      final list = _webDb['daily_tasks']!;
      for (var i = 0; i < list.length; i++) {
        if (list[i]['uid'] == uid && list[i]['challengeId'] == challengeId) {
          list[i] = {...list[i], 'isCompleted': 0};
        }
      }
    } else {
      final db = await database;
      await db?.update('daily_tasks', {'isCompleted': 0},
          where: 'uid = ? AND challengeId = ?', whereArgs: [uid, challengeId]);
    }
  }

  // ── User profile methods ──────────────────────────────────

  Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    if (kIsWeb) {
       final results = _webDb['user_profile']!.where((p) => p['uid'] == uid);
       return results.isEmpty ? null : results.first;
    }
    final db = await database;
    final result = await db?.query('user_profile', where: 'uid = ?', whereArgs: [uid]);
    return (result?.isEmpty ?? true) ? null : result!.first;
  }

  Future<void> upsertUserProfile(Map<String, dynamic> data) async {
    if (kIsWeb) {
       _webDb['user_profile']?.removeWhere((p) => p['uid'] == data['uid']);
       _webDb['user_profile']?.add(Map.from(data));
       return;
    }
    final db = await database;
    await db?.insert('user_profile', data, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateUserProfile(String uid, Map<String, dynamic> data) async {
    if (kIsWeb) {
      final list = _webDb['user_profile']!;
      final index = list.indexWhere((p) => p['uid'] == uid);
      if (index != -1) {
        list[index] = {...list[index], ...data};
      } else {
        upsertUserProfile({'uid': uid, ...data});
      }
      return;
    }
    final db = await database;
    if (db == null) return;
    await db.update('user_profile', data, where: 'uid = ?', whereArgs: [uid]);
  }

  Future<void> markSynced(int challengeId) async {
    final uid = _currentUid;
    if (uid == null || kIsWeb) return;
    final db = await database;
    await db?.update('user_challenges', {'needsSync': 0},
        where: 'uid = ? AND challengeId = ?', whereArgs: [uid, challengeId]);
  }
}
