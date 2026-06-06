// lib/data/challenge_id_mapping.dart

/// Maps the seed data keys to challenge IDs used in the database
final Map<String, int> challengeKeyToId = {
  'quran_habit': 1,
  'salah_builder': 2,
  'daily_dhikr': 3,
  'morning_evening_adhkar': 4,
  'character_akhlaq': 5,
  'charity_sadaqah': 6,
};

/// Maps challenge IDs to seed data keys
final Map<int, String> challengeIdToKey = {
  1: 'quran_habit',
  2: 'salah_builder',
  3: 'daily_dhikr',
  4: 'morning_evening_adhkar',
  5: 'character_akhlaq',
  6: 'charity_sadaqah',
};

/// Gets the seed data key for a challenge ID
String? getKeyForChallengeId(int id) => challengeIdToKey[id];

/// Gets the challenge ID for a seed data key
int? getIdForKey(String key) => challengeKeyToId[key];
