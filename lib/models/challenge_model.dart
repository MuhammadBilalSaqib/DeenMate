import '../data/challenge_seed_data.dart';

class DayTask {
  final String title;
  final String description;

  const DayTask({required this.title, required this.description});
}

class ChallengeDefinition {
  final int id;
  final String name;
  final String difficulty;
  final int totalDays;
  final String description;
  final String inspiration;
  final String imagePath;
  final Map<int, List<DayTask>> tasksByDay;

  ChallengeDefinition({
    required this.id,
    required this.name,
    required this.difficulty,
    required this.totalDays,
    required this.description,
    required this.inspiration,
    required this.imagePath,
    required this.tasksByDay,
  });

  List<DayTask> tasksForDay(int day) => tasksByDay[day] ?? [];
}

final List<ChallengeDefinition> allChallenges = _loadChallengesFromSeed();

List<ChallengeDefinition> _loadChallengesFromSeed() {
  final List<ChallengeDefinition> challenges = [];
  int index = 0;

  completeChallengeDatabase.forEach((key, value) {
    final tasksByDay = <int, List<DayTask>>{};
    final tasksMap = value['tasks'] as Map<String, dynamic>;

    tasksMap.forEach((dayStr, taskList) {
      final day = int.parse(dayStr);
      final tasks = (taskList as List)
          .map((task) => DayTask(title: task as String, description: ''))
          .toList();
      tasksByDay[day] = tasks;
    });

    index++;
    challenges.add(ChallengeDefinition(
      id: index,
      name: value['name'],
      difficulty: value['difficulty'],
      totalDays: tasksMap.length,
      description: value['description'],
      inspiration: value['inspiration'] ?? value['description'],
      imagePath: _getImagePath(index),
      tasksByDay: tasksByDay,
    ));
  });

  return challenges;
}

String _getImagePath(int id) {
  final images = {
    1: 'assets/images/quran.png',
    2: 'assets/images/namaz.png',
    3: 'assets/images/zikr.png',
    4: 'assets/images/gooddeeds.png',
    5: 'assets/images/nomusic.png',
    6: 'assets/images/fulltransformation.png',
  };
  return images[id] ?? 'assets/images/home.png';
}
