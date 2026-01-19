import 'db_helper.dart';
import 'task_entity.dart';
import 'firestore_sync.dart';

class TaskDao {
  final dbHelper = DBHelper.instance;

  /// Insert or update task locally and sync to Firestore
  Future<int> upsertTask(TaskEntity task) async {
    final db = await dbHelper.database;
    int id;

    if (task.id == null) {
      id = await db.insert('tasks', task.toMap()..['synced'] = 0);
    } else {
      await db.update(
        'tasks',
        task.toMap()..['synced'] = 0,
        where: 'id = ?',
        whereArgs: [task.id],
      );
      id = task.id!;
    }

    // Firestore sync
    FirestoreSync.instance.syncTask(task.copyWith(id: id));

    return id;
  }

  /// Fetch all tasks
  Future<List<TaskEntity>> getAllTasks() async {
    final db = await dbHelper.database;
    final result = await db.query('tasks', orderBy: 'created_at DESC');
    return result.map((row) => TaskEntity.fromMap(row)).toList();
  }

  /// Delete task
  Future<void> deleteTask(int id) async {
    final db = await dbHelper.database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
    await FirestoreSync.instance.deleteTask(id);
  }

  /// Sync unsynced tasks (can call at app start)
  Future<void> syncPendingTasks() async {
    final db = await dbHelper.database;
    final pending = await db.query(
      'tasks',
      where: 'synced = ?',
      whereArgs: [0],
    );

    for (final row in pending) {
      final task = TaskEntity.fromMap(row);
      await FirestoreSync.instance.syncTask(task);
    }
  }
}
