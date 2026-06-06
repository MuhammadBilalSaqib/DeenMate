class UserProgressModel {
  final String userId;
  final int dayStreak;
  final int totalPoints;
  final String level;
  final String rank;
  final int challengesCompleted;
  final int totalChallenges;
  final Map<String, double> milestones;
  final List<String> unlockedBadges;
  final DateTime? lastActiveDate;

  UserProgressModel({
    required this.userId,
    required this.dayStreak,
    required this.totalPoints,
    required this.level,
    required this.rank,
    required this.challengesCompleted,
    required this.totalChallenges,
    required this.milestones,
    required this.unlockedBadges,
    this.lastActiveDate,
  });

  factory UserProgressModel.fromFirestore(Map<String, dynamic> data) {
    return UserProgressModel(
      userId: data['userId'] ?? '',
      dayStreak: data['dayStreak'] ?? 0,
      totalPoints: data['totalPoints'] ?? 0,
      level: data['level'] ?? 'Level 1',
      rank: data['rank'] ?? 'Beginner',
      challengesCompleted: data['challengesCompleted'] ?? 0,
      totalChallenges: data['totalChallenges'] ?? 6,
      milestones: Map<String, double>.from(data['milestones'] ?? {}),
      unlockedBadges: List<String>.from(data['unlockedBadges'] ?? []),
      lastActiveDate: data['lastActiveDate'] != null
          ? (data['lastActiveDate'] as DateTime)
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'dayStreak': dayStreak,
      'totalPoints': totalPoints,
      'level': level,
      'rank': rank,
      'challengesCompleted': challengesCompleted,
      'totalChallenges': totalChallenges,
      'milestones': milestones,
      'unlockedBadges': unlockedBadges,
      'lastActiveDate': lastActiveDate,
    };
  }

  double get overallProgress =>
      totalChallenges > 0 ? challengesCompleted / totalChallenges : 0.0;

  bool hasBadge(String badgeName) => unlockedBadges.contains(badgeName);
}
