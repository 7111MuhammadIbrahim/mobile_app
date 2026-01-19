import 'package:cloud_firestore/cloud_firestore.dart';
import 'task_entity.dart';
import 'db_helper.dart';
import '../authentication/auth_manager.dart';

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
}
