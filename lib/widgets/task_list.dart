import 'package:flutter/material.dart';
import 'task_card.dart';
import '../models/task_model.dart';

class TaskList extends StatelessWidget {
  final List<TaskModel> tasks;
  final void Function(TaskModel)? onTaskTap;
  final void Function(TaskModel)? onTaskDelete; // ✅ Add delete callback

  const TaskList({
    super.key,
    required this.tasks,
    this.onTaskTap,
    this.onTaskDelete, // optional
  });

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) {
      return Center(
        child: Text(
          'No tasks yet',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return TaskCard(
          task: task,
          onTap: () {
            if (onTaskTap != null) onTaskTap!(task);
          },
          onDelete: onTaskDelete != null
              ? () => onTaskDelete!(task)
              : null, // ✅ Pass delete callback to TaskCard
        );
      },
    );
  }
}
