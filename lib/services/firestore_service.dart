import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionPath = 'tasks';

  // Stream of tasks
  Stream<List<Task>> getTasks() {
    return _firestore.collection(_collectionPath).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => Task.fromFirestore(doc)).toList();
    });
  }

  // Add a new task
  Future<void> addTask(Task task) {
    return _firestore.collection(_collectionPath).add(task.toMap());
  }

  // Update an existing task
  Future<void> updateTask(Task task) {
    return _firestore.collection(_collectionPath).doc(task.id).update(task.toMap());
  }

  // Delete a task
  Future<void> deleteTask(String taskId) {
    return _firestore.collection(_collectionPath).doc(taskId).delete();
  }

  // Toggle task completion status
  Future<void> toggleTaskCompletion(Task task) {
    return _firestore.collection(_collectionPath).doc(task.id).update({
      'isCompleted': !task.isCompleted,
    });
  }
}
