import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../models/grade_model.dart';
import '../services/hive_service.dart';

class AppProvider with ChangeNotifier {
  List<TaskModel> _tasks = [];
  List<GradeModel> _grades = [];
  bool _isDarkMode = false;
  
  // Profile Info
  String _studentName = 'Student';
  String _studentId = '';
  String _schoolName = '';

  List<TaskModel> get tasks => _tasks;
  List<GradeModel> get grades => _grades;
  bool get isDarkMode => _isDarkMode;
  String get studentName => _studentName;
  String get studentId => _studentId;
  String get schoolName => _schoolName;

  void updateProfile(String name, String id, String school) {
    _studentName = name;
    _studentId = id;
    _schoolName = school;
    
    final settingsBox = HiveService.getSettingsBox();
    settingsBox.put('studentName', name);
    settingsBox.put('studentId', id);
    settingsBox.put('schoolName', school);
    
    notifyListeners();
  }

  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    HiveService.getSettingsBox().put('isDarkMode', _isDarkMode);
    notifyListeners();
  }

  void loadData() {
    _tasks = HiveService.getTasksBox().values.toList();
    _grades = HiveService.getGradesBox().values.toList();
    
    final settingsBox = HiveService.getSettingsBox();
    _isDarkMode = settingsBox.get('isDarkMode', defaultValue: false);
    _studentName = settingsBox.get('studentName', defaultValue: 'Student');
    _studentId = settingsBox.get('studentId', defaultValue: '');
    _schoolName = settingsBox.get('schoolName', defaultValue: '');
    
    // Add sample data if empty for a better first-time experience
    if (_tasks.isEmpty && _grades.isEmpty) {
      _addSampleData();
    }
    
    notifyListeners();
  }

  void _addSampleData() {
    final now = DateTime.now();
    
    final sampleTasks = [
      TaskModel(
        id: 'sample1',
        title: 'Review Calculus Notes',
        description: 'Prepare for Friday\'s quiz',
        category: 'Homework',
        dueDate: now.add(const Duration(days: 2)),
      ),
      TaskModel(
        id: 'sample2',
        title: 'Submit Biology Project',
        description: 'Email the PDF to Dr. Smith',
        category: 'Project',
        dueDate: now.add(const Duration(days: 1)),
      ),
    ];

    final sampleGrades = [
      GradeModel(
        id: 'sample_g1',
        title: 'Mathematics Quiz 1',
        type: 'Quiz',
        score: 9,
        maxScore: 10,
        date: now.subtract(const Duration(days: 5)),
        weight: 15,
      ),
      GradeModel(
        id: 'sample_g2',
        title: 'English Midterm',
        type: 'Exam',
        score: 85,
        maxScore: 100,
        date: now.subtract(const Duration(days: 10)),
        weight: 35,
      ),
    ];

    for (var t in sampleTasks) addTask(t);
    for (var g in sampleGrades) addGrade(g);
  }

  // Task Methods
  Future<void> addTask(TaskModel task) async {
    await HiveService.addTask(task);
    _tasks.add(task);
    notifyListeners();
  }

  Future<void> toggleTaskStatus(TaskModel task) async {
    task.isCompleted = !task.isCompleted;
    await task.save();
    notifyListeners();
  }

  Future<void> updateTask(TaskModel task) async {
    await task.save();
    notifyListeners();
  }

  Future<void> deleteTask(TaskModel task) async {
    await task.delete();
    _tasks.remove(task);
    notifyListeners();
  }

  // Grade Methods
  Future<void> addGrade(GradeModel grade) async {
    await HiveService.addGrade(grade);
    _grades.add(grade);
    notifyListeners();
  }

  Future<void> deleteGrade(GradeModel grade) async {
    await grade.delete();
    _grades.remove(grade);
    notifyListeners();
  }

  // Grade Computation Logic
  double calculateOverallAverage() {
    if (_grades.isEmpty) return 0.0;
    
    double totalWeightedScore = 0.0;
    double totalWeight = 0.0;

    for (var grade in _grades) {
      double percentage = (grade.score / grade.maxScore) * 100;
      totalWeightedScore += (percentage * grade.weight);
      totalWeight += grade.weight;
    }

    if (totalWeight == 0) return 0.0;
    return totalWeightedScore / totalWeight;
  }

}
