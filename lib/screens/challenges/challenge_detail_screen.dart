import 'package:flutter/material.dart';
import '../../models/challenge_model.dart';
import '../../core/widgets/challenge_detail_layout.dart';

class ChallengeDetailScreen extends StatelessWidget {
  final int challengeId;

  const ChallengeDetailScreen({super.key, required this.challengeId});

  @override
  Widget build(BuildContext context) {
    // Find the challenge definition from our seed data
    final definition = allChallenges.firstWhere(
      (c) => c.id == challengeId,
      orElse: () => allChallenges.first,
    );

    return ChallengeDetailLayout(
      definition: definition,
    );
  }
}
