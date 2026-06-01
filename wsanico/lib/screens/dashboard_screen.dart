import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import '../provider/app_provider.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final theme = Theme.of(context);
    final average = provider.calculateOverallAverage();
    final pendingTasks = provider.tasks.where((t) => !t.isCompleted).length;
    final completedTasks = provider.tasks.length - pendingTasks;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 40.0, vertical: 32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome back, ${provider.studentName}!',
            style: TextStyle(
              fontSize: 28, 
              fontWeight: FontWeight.bold, 
              color: theme.colorScheme.onSurface,
            ),
          ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.1),
          const SizedBox(height: 8),
          Text(
            'Keep up the great work and stay organized.',
            style: TextStyle(
              fontSize: 16, 
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
          const SizedBox(height: 48),
          
          // Hero GPA Card with Integrated Graph
          _buildGPACard(provider, average).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1),
          const SizedBox(height: 24),
          
          // Row for Pending & Completed
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  context,
                  title: 'Pending',
                  value: '$pendingTasks',
                  icon: Icons.checklist_rtl_rounded,
                  color: const Color(0xFFF59E0B),
                  width: double.infinity,
                ).animate().fadeIn(delay: 400.ms).slideX(begin: -0.1),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: _buildSummaryCard(
                  context,
                  title: 'Completed',
                  value: '$completedTasks',
                  icon: Icons.task_alt_rounded,
                  color: const Color(0xFF10B981),
                  width: double.infinity,
                ).animate().fadeIn(delay: 500.ms).slideX(begin: 0.1),
              ),
            ],
          ),
          
          const SizedBox(height: 48),

          // Task Completion Donut Chart
          if (provider.tasks.isNotEmpty)
            _buildTaskPieChart(context, completedTasks, pendingTasks)
                .animate().fadeIn(delay: 600.ms).slideY(begin: 0.05),

          const SizedBox(height: 48),
          
          Text(
            'Recent Activity',
            style: TextStyle(
              fontSize: 20, 
              fontWeight: FontWeight.bold, 
              color: theme.colorScheme.onSurface,
            ),
          ).animate().fadeIn(delay: 800.ms),
          const SizedBox(height: 16),
          _buildRecentActivity(context, provider).animate().fadeIn(delay: 900.ms).slideY(begin: 0.05),
        ],
      ),
    );
  }

  Widget _buildTaskPieChart(BuildContext context, int completed, int pending) {
    final theme = Theme.of(context);
    return Container(
      height: 300,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(theme.brightness == Brightness.dark ? 0.2 : 0.04),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Column(
        children: [
          Text(
            'Task Progress', 
            style: TextStyle(
              fontWeight: FontWeight.bold, 
              fontSize: 16,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: PieChart(
              PieChartData(
                sectionsSpace: 0,
                centerSpaceRadius: 40,
                sections: [
                  PieChartSectionData(
                    color: const Color(0xFF10B981),
                    value: completed.toDouble(),
                    title: '$completed',
                    radius: 50,
                    titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  PieChartSectionData(
                    color: const Color(0xFFF59E0B),
                    value: pending.toDouble(),
                    title: '$pending',
                    radius: 50,
                    titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegend(context, const Color(0xFF10B981), 'Done'),
              const SizedBox(width: 16),
              _buildLegend(context, const Color(0xFFF59E0B), 'Left'),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildLegend(BuildContext context, Color color, String label) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(
          label, 
          style: TextStyle(
            fontSize: 12, 
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildRecentActivity(BuildContext context, AppProvider provider) {
    final theme = Theme.of(context);
    final recentTasks = provider.tasks.take(3).toList();
    final recentGrades = provider.grades.take(3).toList();

    if (recentTasks.isEmpty && recentGrades.isEmpty) {
      return Container(
        height: 100,
        width: double.infinity,
        decoration: BoxDecoration(
          color: theme.colorScheme.surface, 
          borderRadius: BorderRadius.circular(16), 
          border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
        ),
        child: Center(
          child: Text(
            'No activity yet.', 
            style: TextStyle(color: theme.colorScheme.outline),
          ),
        ),
      );
    }

    return Column(
      children: [
        ...recentTasks.map((t) => _buildRecentItem(context, t.title, 'Task • ${t.category}', Icons.task_alt, const Color(0xFF6366F1))),
        ...recentGrades.map((g) => _buildRecentItem(context, g.title, 'Grade • ${g.type}', Icons.assessment_rounded, const Color(0xFF10B981))),
      ],
    );
  }

  Widget _buildRecentItem(BuildContext context, String title, String subtitle, IconData icon, Color color) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface, 
        borderRadius: BorderRadius.circular(16), 
        border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title, 
                  style: TextStyle(
                    fontWeight: FontWeight.bold, 
                    fontSize: 14,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                Text(
                  subtitle, 
                  style: TextStyle(
                    color: theme.colorScheme.onSurfaceVariant, 
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: theme.colorScheme.outline),
        ],
      ),
    );
  }

  Widget _buildGPACard(AppProvider provider, double average) {
    final grades = provider.grades.toList();
    grades.sort((a, b) => a.date.compareTo(b.date));
    
    final spots = grades.asMap().entries.map((e) {
      final percentage = (e.value.score / e.value.maxScore) * 100;
      return FlSpot(e.key.toDouble(), percentage);
    }).toList();

    return Container(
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
            flex: 2,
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
          if (spots.length > 1)
            Expanded(
              flex: 3,
              child: SizedBox(
                height: 80,
                child: LineChart(
                  LineChartData(
                    gridData: const FlGridData(show: false),
                    titlesData: const FlTitlesData(show: false),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        color: Colors.white.withOpacity(0.5),
                        barWidth: 3,
                        dotData: const FlDotData(show: false),
                        belowBarData: BarAreaData(
                          show: true,
                          color: Colors.white.withOpacity(0.1),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            const Icon(Icons.auto_graph_rounded, color: Colors.white38, size: 64),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context, {required String title, required String value, required IconData icon, required Color color, required double width}) {
    final theme = Theme.of(context);
    final cardWidth = width < 250 ? double.infinity : width;
    return Container(
      width: cardWidth,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(theme.brightness == Brightness.dark ? 0.2 : 0.04),
            blurRadius: 20, 
            offset: const Offset(0, 10),
          )
        ],
        border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 24),
          Text(
            value, 
            style: TextStyle(
              fontSize: 32, 
              fontWeight: FontWeight.bold, 
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title, 
            style: TextStyle(
              fontSize: 14, 
              color: theme.colorScheme.onSurfaceVariant, 
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
