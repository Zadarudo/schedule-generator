import 'dart:convert';

class Task {
  final String id;
  final String name;
  final int durationMinutes;
  final String priority; // 'high', 'medium', 'low'
  final String? deadline;
  final String? notes;
  bool isCompleted;

  Task({
    required this.id,
    required this.name,
    required this.durationMinutes,
    required this.priority,
    this.deadline,
    this.notes,
    this.isCompleted = false,
  });

  Task copyWith({
    String? id,
    String? name,
    int? durationMinutes,
    String? priority,
    String? deadline,
    String? notes,
    bool? isCompleted,
  }) {
    return Task(
      id: id ?? this.id,
      name: name ?? this.name,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      priority: priority ?? this.priority,
      deadline: deadline ?? this.deadline,
      notes: notes ?? this.notes,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'durationMinutes': durationMinutes,
        'priority': priority,
        'deadline': deadline,
        'notes': notes,
        'isCompleted': isCompleted,
      };

  factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json['id'],
        name: json['name'],
        durationMinutes: json['durationMinutes'],
        priority: json['priority'],
        deadline: json['deadline'],
        notes: json['notes'],
        isCompleted: json['isCompleted'] ?? false,
      );

  String toJsonString() => jsonEncode(toJson());
}
