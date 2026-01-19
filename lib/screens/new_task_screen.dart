import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../enums/task_status.dart';
import '../theme/app_colors.dart';

class NewTaskScreen extends StatefulWidget {
  final TaskModel? existingTask; // Null for new task, filled for edit
  final void Function(TaskModel task) onSave; // Callback to save task

  const NewTaskScreen({super.key, this.existingTask, required this.onSave});

  @override
  State<NewTaskScreen> createState() => _NewTaskScreenState();
}

class _NewTaskScreenState extends State<NewTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _title;
  String? _description;
  late TaskStatus _status;

  @override
  void initState() {
    super.initState();
    _title = widget.existingTask?.title ?? '';
    _description = widget.existingTask?.description;
    _status = widget.existingTask?.status ?? TaskStatus.pending;
  }

  void _handleSave() {
    if (!_formKey.currentState!.validate()) return;

    _formKey.currentState!.save();

    final now = DateTime.now();
    final task = TaskModel(
      id: widget.existingTask?.id,
      title: _title,
      description: _description,
      status: _status,
      createdAt: widget.existingTask?.createdAt ?? now,
      updatedAt: now,
    );

    widget.onSave(task);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    // final theme = Theme.of(context);
    final isEditing = widget.existingTask != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Task' : 'New Task'),
        actions: [
          IconButton(icon: const Icon(Icons.check), onPressed: _handleSave),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // ===== Title =====
              TextFormField(
                initialValue: _title,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
                textInputAction: TextInputAction.next,
                onSaved: (value) => _title = value!.trim(),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter title'
                    : null,
              ),
              const SizedBox(height: 16),

              // ===== Description =====
              TextFormField(
                initialValue: _description,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                onSaved: (value) => _description = value?.trim(),
              ),
              const SizedBox(height: 16),

              // ===== Status =====
              DropdownButtonFormField<TaskStatus>(
                value: _status,
                items: TaskStatus.values
                    .map(
                      (status) => DropdownMenuItem(
                        value: status,
                        child: Text(status.label),
                      ),
                    )
                    .toList(),
                decoration: const InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  if (value != null) setState(() => _status = value);
                },
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _handleSave,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.check),
      ),
    );
  }
}
