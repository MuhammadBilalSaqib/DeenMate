import 'package:flutter/material.dart';
import '../../../core/widgets/challenge_detail_layout.dart';
import '../../../models/challenge_model.dart';

class FullTransformationChallengeScreen extends StatelessWidget {
  const FullTransformationChallengeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final definition = allChallenges.firstWhere((c) => c.id == 6);
    return ChallengeDetailLayout(definition: definition);
  }
}
