import 'package:hive/hive.dart';

part 'grade_model.g.dart';

@HiveType(typeId: 1)
class GradeModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String title;

  @HiveField(2)
  late String type; // Quiz, Exam, Activity, Performance, Attendance

  @HiveField(3)
  late double score;

  @HiveField(4)
  late double maxScore;

  @HiveField(5)
  late DateTime date;

  @HiveField(6)
  late double weight;

  GradeModel({
    required this.id,
    required this.title,
    required this.type,
    required this.score,
    required this.maxScore,
    required this.date,
    required this.weight,
  });
}
