import 'package:flutter/material.dart';
import '../../../core/widgets/challenge_detail_layout.dart';
import '../../../models/challenge_model.dart';

class AzkarChallengeScreen extends StatelessWidget {
  const AzkarChallengeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final definition = allChallenges.firstWhere((c) => c.id == 3);
    return ChallengeDetailLayout(definition: definition);
  }
}
