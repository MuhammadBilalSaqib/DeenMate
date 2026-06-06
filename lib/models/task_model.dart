class TaskModel {
  final int? id;
  final int challengeId;
  final int dayNumber;
  final String taskTitle;
  final String taskDescription;
  final bool isCompleted;

  const TaskModel({
    this.id,
    required this.challengeId,
    required this.dayNumber,
    required this.taskTitle,
    required this.taskDescription,
    this.isCompleted = false,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'challengeId': challengeId,
        'dayNumber': dayNumber,
        'taskTitle': taskTitle,
        'taskDescription': taskDescription,
        'isCompleted': isCompleted ? 1 : 0,
      };

  factory TaskModel.fromMap(Map<String, dynamic> map) => TaskModel(
        id: map['id'] as int?,
        challengeId: map['challengeId'] as int,
        dayNumber: map['dayNumber'] as int,
        taskTitle: map['taskTitle'] as String,
        taskDescription: map['taskDescription'] as String,
        isCompleted: (map['isCompleted'] as int) == 1,
      );
}