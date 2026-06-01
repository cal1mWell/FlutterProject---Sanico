import 'package:hive_flutter/hive_flutter.dart';
import '../models/task_model.dart';
import '../models/grade_model.dart';

class HiveService {
  static const String tasksBoxName = 'tasksBox';
  static const String gradesBoxName = 'gradesBox';
  static const String settingsBoxName = 'settingsBox';

  static Future<void> init() async {
    await Hive.initFlutter();

    // Register Adapters
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(TaskModelAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(GradeModelAdapter());

    // Open Boxes
    await Hive.openBox<TaskModel>(tasksBoxName);
    await Hive.openBox<GradeModel>(gradesBoxName);
    await Hive.openBox(settingsBoxName);
  }

  // Settings Box
  static Box getSettingsBox() => Hive.box(settingsBoxName);

  // Task Operations
  static Box<TaskModel> getTasksBox() => Hive.box<TaskModel>(tasksBoxName);

  static Future<void> addTask(TaskModel task) async {
    final box = getTasksBox();
    await box.put(task.id, task);
  }

  static Future<void> updateTask(TaskModel task) async {
    await task.save();
  }

  static Future<void> deleteTask(TaskModel task) async {
    await task.delete();
  }

  // Grade Operations
  static Box<GradeModel> getGradesBox() => Hive.box<GradeModel>(gradesBoxName);

  static Future<void> addGrade(GradeModel grade) async {
    final box = getGradesBox();
    await box.put(grade.id, grade);
  }

  static Future<void> updateGrade(GradeModel grade) async {
    await grade.save();
  }

  static Future<void> deleteGrade(GradeModel grade) async {
    await grade.delete();
  }
}
