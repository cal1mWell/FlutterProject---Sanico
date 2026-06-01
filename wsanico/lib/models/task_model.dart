import 'package:hive/hive.dart';

part 'task_model.g.dart';

@HiveType(typeId: 0)
class TaskModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String title;

  @HiveField(2)
  late String description;

  @HiveField(3)
  late String category; // Homework, Project, Quiz/Exam Prep, Activity, Personal

  @HiveField(4)
  late DateTime dueDate;

  @HiveField(5)
  late bool isCompleted;

  TaskModel({
    required this.id,
    required this.title,
    this.description = '',
    required this.category,
    required this.dueDate,
    this.isCompleted = false,
  });
}
