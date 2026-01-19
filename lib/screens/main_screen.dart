import 'package:flutter/material.dart';
import '../widgets/task_list.dart';
import '../theme/app_colors.dart';
import '../models/task_model.dart';
import '../enums/task_status.dart';
import '../screens/new_task_screen.dart';
import '../services/database/task_dao.dart';
import '../services/database/task_entity.dart';
import '../services/authentication/auth_manager.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final TaskDao _taskDao = TaskDao();
  List<TaskModel> _tasks = [];
  TaskStatus? _filterStatus; // null = All tasks

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    try {
      // Load tasks from Firestore (primary source - cloud synced data)
      final firestoreTasks = await _taskDao.getAllTasksFromFirestore();
      
      setState(() {
        _tasks = firestoreTasks
            .map(
              (e) => TaskModel(
                id: e.id,
                title: e.title,
                description: e.description,
                status: e.status,
                createdAt: DateTime.parse(e.createdAt),
                updatedAt: DateTime.parse(e.updatedAt),
              ),
            )
            .toList();
      });
    } catch (e) {
      print('Error loading from Firestore: $e');
      // Fallback to local SQLite if Firestore fails (offline scenario)
      try {
        final localTasks = await _taskDao.getAllTasks();
        setState(() {
          _tasks = localTasks
              .map(
                (e) => TaskModel(
                  id: e.id,
                  title: e.title,
                  description: e.description,
                  status: e.status,
                  createdAt: DateTime.parse(e.createdAt),
                  updatedAt: DateTime.parse(e.updatedAt),
                ),
              )
              .toList();
        });
      } catch (localError) {
        print('Error loading from SQLite: $localError');
      }
    }

    // Sync any pending unsynced tasks to Firestore
    await _taskDao.syncPendingTasks();
  }

  Future<void> _addOrEditTask(TaskModel task) async {
    final entity = TaskEntity(
      id: task.id,
      title: task.title,
      description: task.description,
      status: task.status,
      createdAt: task.createdAt.toIso8601String(),
      updatedAt: task.updatedAt.toIso8601String(),
      synced: 0,
    );

    await _taskDao.upsertTask(entity);
    await _loadTasks(); // Refresh list
  }

  Future<void> _deleteTask(TaskModel task) async {
    await _taskDao.deleteTask(task.id!); // Delete locally
    await _taskDao.deleteTask(task.id!); // Delete from Firestore
    await _loadTasks(); // Refresh list
  }

  void _openNewTaskScreen([TaskModel? existingTask]) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => NewTaskScreen(
          existingTask: existingTask,
          onSave: (task) => _addOrEditTask(task),
        ),
      ),
    );
  }

  void _onTaskTap(TaskModel task) {
    _openNewTaskScreen(task); // Edit
  }

  /// Handle logout
  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Logout',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      try {
        await AuthManager().signOut();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Logged out successfully'),
              backgroundColor: AppColors.completed,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Failed to logout'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  List<TaskModel> get _filteredTasks {
    if (_filterStatus == null) return _tasks;

    // Optional: sort by createdAt descending within status
    final filtered = _tasks.where((t) => t.status == _filterStatus).toList();
    filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final userEmail = AuthManager().getCurrentUserEmail() ?? 'User';

    return Scaffold(
      appBar: AppBar(
        title: const Text('TaskFlow'),
        centerTitle: false,
        actions: [
          // User email info
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                userEmail,
                style: const TextStyle(fontSize: 12),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          // Logout button
          PopupMenuButton(
            itemBuilder: (context) => [
              PopupMenuItem(
                onTap: _handleLogout,
                child: Row(
                  children: [
                    Icon(Icons.logout, color: theme.colorScheme.error),
                    const SizedBox(width: 8),
                    Text('Logout', style: TextStyle(
                      color: theme.colorScheme.error,
                    )),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ===== Header Section =====
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ===== Top Row: Title + Task Count =====
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Your Tasks',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    // Task count badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 4,
                        horizontal: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${_filteredTasks.length} tasks',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 6),

                // ===== Subtitle + Filter Row =====
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Stay organized and focused',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    DropdownButton<TaskStatus?>(
                      value: _filterStatus,
                      items: [
                        const DropdownMenuItem(value: null, child: Text('All')),
                        ...TaskStatus.values.map(
                          (status) => DropdownMenuItem(
                            value: status,
                            child: Row(
                              children: [
                                Icon(
                                  _statusIcon(status),
                                  color: _statusColor(status),
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(status.label),
                              ],
                            ),
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _filterStatus = value;
                        });
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // ===== Task List =====
          Expanded(
            child: TaskList(
              tasks: _filteredTasks,
              onTaskTap: _onTaskTap,
              onTaskDelete: _deleteTask,
            ),
          ),
        ],
      ),

      // ===== Floating Action Button =====
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 2,
        onPressed: () => _openNewTaskScreen(),
        child: const Icon(Icons.add),
      ),
    );
  }

  // ===== Helpers for Dropdown =====
  IconData _statusIcon(TaskStatus status) {
    switch (status) {
      case TaskStatus.pending:
        return Icons.schedule;
      case TaskStatus.ongoing:
        return Icons.autorenew;
      case TaskStatus.completed:
        return Icons.check_circle;
    }
  }

  Color _statusColor(TaskStatus status) {
    switch (status) {
      case TaskStatus.pending:
        return AppColors.pending;
      case TaskStatus.ongoing:
        return AppColors.ongoing;
      case TaskStatus.completed:
        return AppColors.completed;
    }
  }
}
