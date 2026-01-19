import 'package:flutter/foundation.dart';
import '../../enums/task_status.dart';

@immutable
class TaskEntity {
  final int? id;
  final String? userId; // Firebase UID for Firestore
  final String title;
  final String? description;
  final TaskStatus status;
  final String createdAt;
  final String updatedAt;
  final int synced; // 0 = not synced, 1 = synced

  const TaskEntity({
    this.id,
    this.userId,
    required this.title,
    this.description,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.synced = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'status': status.indexValue,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'synced': synced,
    };
  }

  /// Convert to Firestore format with camelCase and string status
  Map<String, dynamic> toMapFirestore() {
    return {
      'userId': userId,
      'title': title,
      'description': description,
      'status':
          status.stringValue, // Convert to 'pending', 'ongoing', 'completed'
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  factory TaskEntity.fromMap(Map<String, dynamic> map) {
    return TaskEntity(
      id: map['id'] as int?,
      userId: map['userId'] as String?,
      title: map['title'] as String,
      description: map['description'] as String?,
      status: TaskStatusExtension.fromInt(map['status'] as int),
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
      synced: map['synced'] as int? ?? 0,
    );
  }

  TaskEntity copyWith({
    int? id,
    String? userId,
    String? title,
    String? description,
    TaskStatus? status,
    String? createdAt,
    String? updatedAt,
    int? synced,
  }) {
    return TaskEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      synced: synced ?? this.synced,
    );
  }
}
