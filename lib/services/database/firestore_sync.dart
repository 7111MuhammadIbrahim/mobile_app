import 'package:cloud_firestore/cloud_firestore.dart';
import 'task_entity.dart';
import 'db_helper.dart';

class FirestoreSync {
  FirestoreSync._privateConstructor();
  static final instance = FirestoreSync._privateConstructor();

  final CollectionReference tasksCollection = FirebaseFirestore.instance
      .collection('tasks');

  /// Sync single task to Firestore
  Future<void> syncTask(TaskEntity task) async {
    try {
      final docId = task.id.toString();
      await tasksCollection
          .doc(docId)
          .set(
            task.toMap()
              ..remove('id')
              ..remove('synced'),
          );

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
