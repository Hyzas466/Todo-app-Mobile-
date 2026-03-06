import 'package:flutter/material.dart';

enum TaskPriority { high, medium, low }

enum TaskCategory { pekerjaan, pribadi, belajar, belanja, lainnya }

extension TaskPriorityExtension on TaskPriority {
  String get label {
    switch (this) {
      case TaskPriority.high:
        return 'Tinggi';
      case TaskPriority.medium:
        return 'Sedang';
      case TaskPriority.low:
        return 'Rendah';
    }
  }

  Color get color {
    switch (this) {
      case TaskPriority.high:
        return const Color(0xFFEF4444);
      case TaskPriority.medium:
        return const Color(0xFFF59E0B);
      case TaskPriority.low:
        return const Color(0xFF10B981);
    }
  }

  IconData get icon {
    switch (this) {
      case TaskPriority.high:
        return Icons.keyboard_double_arrow_up_rounded;
      case TaskPriority.medium:
        return Icons.drag_handle_rounded;
      case TaskPriority.low:
        return Icons.keyboard_arrow_down_rounded;
    }
  }
}

extension TaskCategoryExtension on TaskCategory {
  String get label {
    switch (this) {
      case TaskCategory.pekerjaan:
        return 'Pekerjaan';
      case TaskCategory.pribadi:
        return 'Pribadi';
      case TaskCategory.belajar:
        return 'Belajar';
      case TaskCategory.belanja:
        return 'Belanja';
      case TaskCategory.lainnya:
        return 'Lainnya';
    }
  }

  Color get color {
    switch (this) {
      case TaskCategory.pekerjaan:
        return const Color(0xFF3B82F6);
      case TaskCategory.pribadi:
        return const Color(0xFFEC4899);
      case TaskCategory.belajar:
        return const Color(0xFF06B6D4);
      case TaskCategory.belanja:
        return const Color(0xFF10B981);
      case TaskCategory.lainnya:
        return const Color(0xFFF59E0B);
    }
  }

  IconData get icon {
    switch (this) {
      case TaskCategory.pekerjaan:
        return Icons.work_rounded;
      case TaskCategory.pribadi:
        return Icons.person_rounded;
      case TaskCategory.belajar:
        return Icons.school_rounded;
      case TaskCategory.belanja:
        return Icons.shopping_cart_rounded;
      case TaskCategory.lainnya:
        return Icons.more_horiz_rounded;
    }
  }
}

class Task {
  final String id;
  final String title;
  final String description;
  final TaskCategory category;
  final TaskPriority priority;
  bool isCompleted;
  final DateTime createdAt;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    required this.category,
    required this.priority,
    this.isCompleted = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Task copyWith({
    String? title,
    String? description,
    TaskCategory? category,
    TaskPriority? priority,
    bool? isCompleted,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt,
    );
  }
}
