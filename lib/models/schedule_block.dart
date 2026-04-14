import 'task.dart';

class ScheduleBlock {
  final String id;
  final String type; // 'task' | 'break' | 'buffer'
  final Task? task;
  final DateTime startTime;
  final DateTime endTime;
  final String? label;
  final String? aiReason;

  ScheduleBlock({
    required this.id,
    required this.type,
    required this.startTime,
    required this.endTime,
    this.task,
    this.label,
    this.aiReason,
  });

  int get durationMinutes => endTime.difference(startTime).inMinutes;

  String get displayLabel {
    if (task != null) return task!.name;
    return label ?? (type == 'break' ? 'Break' : 'Buffer');
  }
}
