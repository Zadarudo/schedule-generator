import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/schedule_block.dart';
import '../theme/app_theme.dart';

class ScheduleBlockCard extends StatelessWidget {
  final ScheduleBlock block;

  const ScheduleBlockCard({super.key, required this.block});

  @override
  Widget build(BuildContext context) {
    final isBreak = block.type == 'break';
    final accentColor = isBreak
        ? AppTheme.breakColor
        : (block.task != null
            ? AppTheme.priorityColor(block.task!.priority)
            : AppTheme.primary);
    final bgColor = isBreak
        ? AppTheme.breakSurface
        : (block.task != null
            ? AppTheme.prioritySurface(block.task!.priority)
            : AppTheme.primarySurface);

    final timeFmt = DateFormat('h:mm a');

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Time column
        SizedBox(
          width: 60,
          child: Padding(
            padding: const EdgeInsets.only(top: 12, right: 8),
            child: Text(
              timeFmt.format(block.startTime),
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Color(0xFF888888),
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ),
        // Block bar
        Expanded(
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
              border: Border(
                left: BorderSide(color: accentColor, width: 3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        block.displayLabel,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: accentColor,
                        ),
                      ),
                    ),
                    Text(
                      '${block.durationMinutes} min',
                      style: TextStyle(
                        fontSize: 12,
                        color: accentColor.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
                if (!isBreak && block.task != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    '${timeFmt.format(block.startTime)} – ${timeFmt.format(block.endTime)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: accentColor.withOpacity(0.7),
                    ),
                  ),
                ],
                if (block.aiReason != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    block.aiReason!,
                    style: TextStyle(
                      fontSize: 11,
                      color: accentColor.withOpacity(0.6),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
