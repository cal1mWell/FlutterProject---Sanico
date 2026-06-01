import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../provider/app_provider.dart';
import '../models/grade_model.dart';

class GradesScreen extends StatelessWidget {
  const GradesScreen({super.key});

  Color _getTypeColor(String type) {
    switch (type) {
      case 'Exam': return const Color(0xFFEF4444);
      case 'Quiz': return const Color(0xFFF59E0B);
      case 'Activity': return const Color(0xFF10B981);
      case 'Performance': return const Color(0xFF6366F1);
      case 'Attendance': return const Color(0xFF64748B);
      default: return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final theme = Theme.of(context);
    final average = provider.calculateOverallAverage();
    final grades = provider.grades..sort((a, b) => b.date.compareTo(a.date));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40.0, vertical: 32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Grade Tracker',
            style: TextStyle(
              fontSize: 28, 
              fontWeight: FontWeight.bold, 
              color: theme.colorScheme.onSurface,
            ),
          ).animate().fadeIn().slideX(begin: -0.1),
          const SizedBox(height: 32),
          
          // Overall GPA View
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF6366F1), Color(0xFF4F46E5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF6366F1).withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Overall Weighted Average',
                        style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${average.toStringAsFixed(2)}%',
                        style: const TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.school, color: Colors.white, size: 40),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),
          
          const SizedBox(height: 48),
          
          Text(
            'Recent Grades',
            style: TextStyle(
              fontSize: 20, 
              fontWeight: FontWeight.bold, 
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 24),
          
          Expanded(
            child: grades.isEmpty
                ? Center(
                    child: Text(
                      'No grades recorded yet.',
                      style: TextStyle(color: theme.colorScheme.outline),
                    ),
                  )
                : ListView.separated(
                    itemCount: grades.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final grade = grades[index];
                      final typeColor = _getTypeColor(grade.type);
                      
                      return Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: typeColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(Icons.assessment, color: typeColor),
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    grade.title,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold, 
                                      fontSize: 16,
                                      color: theme.colorScheme.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${grade.type} • ${DateFormat('MMM dd, yyyy').format(grade.date)}',
                                    style: TextStyle(
                                      color: theme.colorScheme.onSurfaceVariant, 
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${grade.score}/${grade.maxScore}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold, 
                                    fontSize: 18,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                ),
                                Text(
                                  'Weight: ${grade.weight}%',
                                  style: TextStyle(
                                    color: theme.colorScheme.outline, 
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 24),
                            IconButton(
                              icon: Icon(Icons.delete_outline, color: theme.colorScheme.outline),
                              onPressed: () => provider.deleteGrade(grade),
                            ),
                          ],
                        ),
                      ).animate().fadeIn(delay: (300 + index * 50).ms).slideX(begin: 0.1);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
