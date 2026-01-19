import 'package:cloud_firestore/cloud_firestore.dart';
import 'task_entity.dart';
import 'db_helper.dart';
import '../authentication/auth_manager.dart';
import '../../enums/task_status.dart';

class FirestoreSync {
  FirestoreSync._privateConstructor();
  static final instance = FirestoreSync._privateConstructor();

  final CollectionReference tasksCollection = FirebaseFirestore.instance
      .collection('tasks');

  /// Sync single task to Firestore
  Future<void> syncTask(TaskEntity task) async {
    try {
      // Get current user ID from AuthManager
      final userId = AuthManager().getCurrentUserId();
      if (userId == null) {
        print('Cannot sync task: User not authenticated');
        return;
      }

      // Add userId to task before syncing
      final taskWithUserId = task.copyWith(userId: userId);
      final docId = task.id.toString();

      await tasksCollection.doc(docId).set(taskWithUserId.toMapFirestore());

      // Mark as synced in local DB
      final db = await DBHelper.instance.database;
      await db.update(
        'tasks',
        {'synced': 1},
        where: 'id = ?',
        whereArgs: [task.id],
      );
    } catch (e) {
      print('Firestore sync failed: $e');
    }
  }

  /// Delete task from Firestore
  Future<void> deleteTask(int id) async {
    try {
      await tasksCollection.doc(id.toString()).delete();
    } catch (e) {
      print('Failed to delete task from Firestore: $e');
    }
  }

  /// Fetch all tasks for current user from Firestore
  Future<List<TaskEntity>> fetchUserTasks() async {
    try {
      final userId = AuthManager().getCurrentUserId();
      if (userId == null) {
        print('Cannot fetch tasks: User not authenticated');
        return [];
      }

      final snapshot = await tasksCollection
          .where('userId', isEqualTo: userId)
          .get();

      final tasks = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return TaskEntity(
          id: int.tryParse(doc.id),
          userId: data['userId'] as String?,
          title: data['title'] as String,
          description: data['description'] as String?,
          status: _parseStatus(data['status']),
          createdAt: data['createdAt'] as String,
          updatedAt: data['updatedAt'] as String,
          synced: 1,
        );
      }).toList();

      return tasks;
    } catch (e) {
      print('Failed to fetch tasks from Firestore: $e');
      return [];
    }
  }

  /// Parse status string to TaskStatus enum
  TaskStatus _parseStatus(dynamic statusValue) {
    if (statusValue is String) {
      switch (statusValue.toLowerCase()) {
        case 'pending':
          return TaskStatus.pending;
        case 'ongoing':
          return TaskStatus.ongoing;
        case 'completed':
          return TaskStatus.completed;
        default:
          return TaskStatus.pending;
      }
    }
    return TaskStatus.pending;
  }
}
