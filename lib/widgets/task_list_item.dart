import 'package:flutter/material.dart';
import '../models/task.dart';
import '../theme/app_theme.dart';

class TaskListItem extends StatelessWidget {
  final Task task;
  final VoidCallback onDelete;
  final VoidCallback onToggle;

  const TaskListItem({
    super.key,
    required this.task,
    required this.onDelete,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.priorityColor(task.priority);
    final surface = AppTheme.prioritySurface(task.priority);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8E8F0), width: 0.5),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: GestureDetector(
          onTap: onToggle,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: task.isCompleted ? color : Colors.transparent,
              border: Border.all(
                color: task.isCompleted ? color : const Color(0xFFCCCCCC),
                width: 1.5,
              ),
            ),
            child: task.isCompleted
                ? const Icon(Icons.check, size: 13, color: Colors.white)
                : null,
          ),
        ),
        title: Text(
          task.name,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: task.isCompleted
                ? const Color(0xFFAAAAAA)
                : const Color(0xFF1A1A2E),
            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  task.priority,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: color,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '${task.durationMinutes} min',
                style: const TextStyle(fontSize: 12, color: Color(0xFF888888)),
              ),
              if (task.deadline != null) ...[
                const SizedBox(width: 6),
                const Text('·', style: TextStyle(color: Color(0xFF888888))),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    task.deadline!,
                    style: const TextStyle(
                        fontSize: 12, color: Color(0xFF888888)),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.close, size: 18, color: Color(0xFFCCCCCC)),
          onPressed: onDelete,
        ),
      ),
    );
  }
}
