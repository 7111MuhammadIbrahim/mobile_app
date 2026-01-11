import 'package:flutter/material.dart';
import 'package:mobile_app/screens/new_task_screen.dart';
import '../models/task_model.dart';
import '../services/firestore_service.dart';
import 'task_card.dart';

class TaskList extends StatelessWidget {
  const TaskList({super.key});

  @override
  Widget build(BuildContext context) {
    final FirestoreService firestoreService = FirestoreService();

    return StreamBuilder<List<Task>>(
      stream: firestoreService.getTasks(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return const Center(child: Text('Something went wrong'));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_box_outline_blank, size: 80, color: Colors.grey),
                SizedBox(height: 16),
                Text('No tasks yet. Add one!', style: TextStyle(fontSize: 18, color: Colors.grey)),
              ],
            ),
          );
        }

        final tasks = snapshot.data!;

        return ListView.builder(
          padding: const EdgeInsets.only(top: 8.0, bottom: 80.0), // Add padding
          itemCount: tasks.length,
          itemBuilder: (context, index) {
            final task = tasks[index];
            return TaskCard(
              task: task,
              onCompleted: (value) {
                firestoreService.toggleTaskCompletion(task);
              },
              onEdit: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => NewTaskScreen(task: task),
                  ),
                );
              },
              onDelete: () => firestoreService.deleteTask(task.id),
            );
          },
        );
      },
    );
  }
}
