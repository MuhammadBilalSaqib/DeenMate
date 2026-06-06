import 'package:flutter/material.dart';
import '../services/challenge_service.dart';

class ChallengeCardData {
  final String imagePath;
  final String title;
  final String subtitle;
  final String progressText;
  final double progressValue;
  final IconData icon;
  final int challengeId;

  ChallengeCardData({
    required this.imagePath,
    required this.title,
    required this.subtitle,
    required this.progressText,
    required this.progressValue,
    required this.icon,
    required this.challengeId,
  });
}

Future<ChallengeCardData> getChallengeCardData(
    int challengeId, String imagePath, String title, IconData icon) async {
  final service = ChallengeService();
  final challenge = await service.getChallengeById(challengeId);

  if (challenge == null) {
    return ChallengeCardData(
      imagePath: imagePath,
      title: title,
      subtitle: 'Not started',
      progressText: '0%',
      progressValue: 0.0,
      icon: icon,
      challengeId: challengeId,
    );
  }

  final currentDay = challenge['currentDay'] as int;
  final totalDays = challenge['totalDays'] as int;
  final isCompleted = (challenge['isChallengeCompleted'] as int) == 1;
  final isCompletedToday = (challenge['isCompletedToday'] as int) == 1;

  final progress = currentDay / totalDays;
  final progressText = isCompleted
      ? 'Complete'
      : isCompletedToday
          ? 'Completed today'
          : '${(progress * 100).toStringAsFixed(0)}%';

  return ChallengeCardData(
    imagePath: imagePath,
    title: title,
    subtitle: isCompleted
        ? 'All days completed'
        : 'Day $currentDay of $totalDays',
    progressText: progressText,
    progressValue: progress,
    icon: icon,
    challengeId: challengeId,
  );
}
