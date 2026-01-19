import 'package:flutter/foundation.dart';
import '../enums/task_status.dart';

@immutable
class TaskModel {
  final int? id; // Local DB ID (nullable for new tasks)
  final String title; // Task title
  final String? description; // Optional description
  final TaskStatus status; // Pending / Ongoing / Completed
  final DateTime createdAt; // Creation timestamp
  final DateTime updatedAt; // Last update timestamp

  const TaskModel({
    this.id,
    required this.title,
    this.description,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  /// CopyWith for easy modifications
  TaskModel copyWith({
    int? id,
    String? title,
    String? description,
    TaskStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Convert to map for SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'status': status.indexValue,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Convert to map for Firestore
  Map<String, dynamic> toMapFirestore() {
    return {
      'title': title,
      'description': description,
      'status': status.indexValue,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Create model from SQLite / Firestore map
  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String?,
      status: TaskStatusExtension.fromInt(map['status'] as int),
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}
