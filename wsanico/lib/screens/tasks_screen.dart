import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../provider/app_provider.dart';
import '../models/task_model.dart';
import '../widgets/add_task_dialog.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final theme = Theme.of(context);
    
    final tasks = provider.tasks.where((task) {
      if (_selectedCategory == 'All') return true;
      if (_selectedCategory == 'Pending') return !task.isCompleted;
      if (_selectedCategory == 'Completed') return task.isCompleted;
      return true;
    }).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40.0, vertical: 32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Task Management',
                style: TextStyle(
                  fontSize: 28, 
                  fontWeight: FontWeight.bold, 
                  color: theme.colorScheme.onSurface,
                ),
              ).animate().fadeIn().slideX(begin: -0.1),
              ElevatedButton.icon(
                onPressed: () async {
                  final task = await showDialog<TaskModel>(
                    context: context,
                    builder: (context) => const AddTaskDialog(),
                  );
                  if (task != null) provider.addTask(task);
                },
                icon: const Icon(Icons.add),
                label: const Text('Add Task'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          
          // Filters
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip(context, 'All'),
                const SizedBox(width: 12),
                _buildFilterChip(context, 'Pending'),
                const SizedBox(width: 12),
                _buildFilterChip(context, 'Completed'),
              ],
            ),
          ),
          const SizedBox(height: 32),
          
          Expanded(
            child: tasks.isEmpty
                ? Center(
                    child: Text(
                      'No tasks found.',
                      style: TextStyle(color: theme.colorScheme.outline),
                    ),
                  )
                : ListView.separated(
                    itemCount: tasks.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      return _buildTaskCard(context, task, provider, index);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(BuildContext context, String category) {
    final isSelected = _selectedCategory == category;
    final theme = Theme.of(context);
    
    return FilterChip(
      selected: isSelected,
      label: Text(category),
      onSelected: (selected) {
        setState(() => _selectedCategory = category);
      },
      selectedColor: const Color(0xFF6366F1).withOpacity(0.2),
      checkmarkColor: const Color(0xFF6366F1),
      labelStyle: TextStyle(
        color: isSelected ? const Color(0xFF6366F1) : theme.colorScheme.onSurfaceVariant,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      backgroundColor: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? const Color(0xFF6366F1) : theme.dividerColor.withOpacity(0.1),
        ),
      ),
    );
  }

  Widget _buildTaskCard(BuildContext context, TaskModel task, AppProvider provider, int index) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: theme.dividerColor.withOpacity(0.1)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(20),
        leading: Checkbox(
          value: task.isCompleted,
          onChanged: (v) => provider.toggleTaskStatus(task),
          activeColor: const Color(0xFF10B981),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
            color: task.isCompleted 
                ? theme.colorScheme.outline 
                : theme.colorScheme.onSurface,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text(
              task.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: theme.colorScheme.onSurfaceVariant, 
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildTag(context, task.category, const Color(0xFF6366F1)),
                const SizedBox(width: 12),
                Icon(Icons.calendar_today_outlined, size: 14, color: theme.colorScheme.outline),
                const SizedBox(width: 4),
                Text(
                  DateFormat('MMM dd, yyyy').format(task.dueDate),
                  style: TextStyle(color: theme.colorScheme.outline, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.edit_outlined, color: theme.colorScheme.outline),
              onPressed: () async {
                final taskToEdit = await showDialog<TaskModel>(
                  context: context,
                  builder: (context) => AddTaskDialog(initialTask: task),
                );
                if (taskToEdit != null) {
                  provider.updateTask(taskToEdit);
                }
              },
            ),
            IconButton(
              icon: Icon(Icons.delete_outline, color: theme.colorScheme.outline),
              onPressed: () => provider.deleteTask(task),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (index * 50).ms).slideY(begin: 0.1);
  }

  Widget _buildTag(BuildContext context, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }
}
