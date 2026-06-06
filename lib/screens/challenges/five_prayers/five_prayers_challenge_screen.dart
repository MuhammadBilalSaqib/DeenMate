import 'package:flutter/material.dart';
import '../../../core/widgets/challenge_detail_layout.dart';
import '../../../models/challenge_model.dart';

class FivePrayersChallengeScreen extends StatelessWidget {
  const FivePrayersChallengeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final definition = allChallenges.firstWhere((c) => c.id == 2);
    return ChallengeDetailLayout(definition: definition);
  }
}
