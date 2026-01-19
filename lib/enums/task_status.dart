enum TaskStatus {
  pending, // 0
  ongoing, // 1
  completed, // 2
}

extension TaskStatusExtension on TaskStatus {
  /// Convert enum to integer (for SQLite / Firestore)
  int get indexValue {
    return index;
  }

  /// Convert enum to string for Firestore (lowercase)
  String get stringValue {
    return name;
  }

  /// Human-readable label
  String get label {
    switch (this) {
      case TaskStatus.pending:
        return 'Pending';
      case TaskStatus.ongoing:
        return 'Ongoing';
      case TaskStatus.completed:
        return 'Completed';
    }
  }

  /// Map integer to enum
  static TaskStatus fromInt(int value) {
    switch (value) {
      case 0:
        return TaskStatus.pending;
      case 1:
        return TaskStatus.ongoing;
      case 2:
        return TaskStatus.completed;
      default:
        return TaskStatus.pending; // default fallback
    }
  }
}
