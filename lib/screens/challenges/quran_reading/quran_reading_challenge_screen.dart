import 'package:flutter/material.dart';
import '../../../core/widgets/challenge_detail_layout.dart';
import '../../../models/challenge_model.dart';

class QuranReadingChallengeScreen extends StatelessWidget {
  const QuranReadingChallengeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final definition = allChallenges.firstWhere((c) => c.id == 1);
    return ChallengeDetailLayout(definition: definition);
  }
}
