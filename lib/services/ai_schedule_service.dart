import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/task.dart';
import '../models/schedule_block.dart';
import '../models/user_preferences.dart';

class AiScheduleService {
  static const String _apiUrl = 'https://api.anthropic.com/v1/messages';
  // Replace with your actual Anthropic API key
  static const String _apiKey = 'AIzaSyA7ZLv2Mb6dFbbV3zqOjKLIvhNmWTwns-M';
  static const String _model = 'claude-sonnet-4-20250514';

  /// Generates an optimized list of ScheduleBlocks from a list of Tasks.
  Future<List<ScheduleBlock>> generateSchedule({
    required List<Task> tasks,
    required UserPreferences prefs,
    required DateTime targetDate,
  }) async {
    final taskDescriptions = tasks.map((t) {
      return '- "${t.name}" | duration: ${t.durationMinutes} min | priority: ${t.priority}'
          '${t.deadline != null ? " | deadline: ${t.deadline}" : ""}'
          '${t.notes != null ? " | notes: ${t.notes}" : ""}';
    }).join('\n');

    final prompt = '''
You are a smart productivity assistant. Generate an optimized daily schedule for the user.

User preferences:
- Work hours: ${prefs.workStartLabel} to ${prefs.workEndLabel}
- Break every: ${prefs.breakIntervalMinutes} minutes of focused work
- Break duration: ${prefs.breakDurationMinutes} minutes

Tasks to schedule:
$taskDescriptions

Rules:
1. Schedule all tasks within working hours (${prefs.workStartHour}:00 to ${prefs.workEndHour}:00).
2. Order tasks intelligently: high-priority and deadline-sensitive tasks first.
3. Insert ${prefs.breakDurationMinutes}-minute breaks after every ${prefs.breakIntervalMinutes} minutes of work.
4. Never overlap blocks.
5. Leave a short 5-minute buffer between task blocks.

Respond ONLY with a JSON array (no markdown, no explanation). Each element must be:
{
  "type": "task" | "break",
  "taskName": "<name if type is task, else null>",
  "startHour": <0-23>,
  "startMinute": <0-59>,
  "endHour": <0-23>,
  "endMinute": <0-59>,
  "reason": "<one short sentence why this is placed here>"
}
''';

    try {
      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'x-api-key': _apiKey,
          'anthropic-version': '2023-06-01',
        },
        body: jsonEncode({
          'model': _model,
          'max_tokens': 2000,
          'messages': [
            {'role': 'user', 'content': prompt}
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['content'][0]['text'] as String;
        return _parseAiResponse(content, tasks, targetDate);
      } else {
        // Fallback to local algorithm on API error
        return _fallbackSchedule(tasks, prefs, targetDate);
      }
    } catch (e) {
      // Fallback to local algorithm on network error
      return _fallbackSchedule(tasks, prefs, targetDate);
    }
  }

  List<ScheduleBlock> _parseAiResponse(
    String content,
    List<Task> tasks,
    DateTime targetDate,
  ) {
    try {
      // Strip any accidental markdown fences
      final cleaned = content
          .replaceAll('```json', '')
          .replaceAll('```', '')
          .trim();

      final List<dynamic> parsed = jsonDecode(cleaned);
      final blocks = <ScheduleBlock>[];

      for (int i = 0; i < parsed.length; i++) {
        final item = parsed[i] as Map<String, dynamic>;
        final type = item['type'] as String;

        final start = DateTime(
          targetDate.year,
          targetDate.month,
          targetDate.day,
          item['startHour'] as int,
          item['startMinute'] as int,
        );
        final end = DateTime(
          targetDate.year,
          targetDate.month,
          targetDate.day,
          item['endHour'] as int,
          item['endMinute'] as int,
        );

        Task? matchedTask;
        if (type == 'task') {
          final taskName = item['taskName'] as String?;
          if (taskName != null) {
            matchedTask = tasks.firstWhere(
              (t) => t.name.toLowerCase() == taskName.toLowerCase(),
              orElse: () => tasks[0],
            );
          }
        }

        blocks.add(ScheduleBlock(
          id: 'block_$i',
          type: type,
          task: matchedTask,
          startTime: start,
          endTime: end,
          label: type == 'break' ? 'Break' : null,
          aiReason: item['reason'] as String?,
        ));
      }

      return blocks;
    } catch (_) {
      // If parsing fails, fall back
      return _fallbackSchedule(tasks, const UserPreferences(), targetDate);
    }
  }

  /// Local fallback scheduler — runs when the API is unavailable.
  List<ScheduleBlock> _fallbackSchedule(
    List<Task> tasks,
    UserPreferences prefs,
    DateTime date,
  ) {
    final sorted = List<Task>.from(tasks)
      ..sort((a, b) {
        const order = {'high': 0, 'medium': 1, 'low': 2};
        return (order[a.priority] ?? 1).compareTo(order[b.priority] ?? 1);
      });

    final blocks = <ScheduleBlock>[];
    int hour = prefs.workStartHour;
    int minute = 0;
    int workSincBreak = 0;
    int blockId = 0;

    DateTime currentTime() => DateTime(date.year, date.month, date.day, hour, minute);

    void advance(int minutes) {
      minute += minutes;
      while (minute >= 60) {
        minute -= 60;
        hour++;
      }
    }

    for (final task in sorted) {
      if (hour >= prefs.workEndHour) break;

      // Insert break if needed
      if (workSincBreak >= prefs.breakIntervalMinutes) {
        final breakStart = currentTime();
        advance(prefs.breakDurationMinutes);
        blocks.add(ScheduleBlock(
          id: 'block_${blockId++}',
          type: 'break',
          startTime: breakStart,
          endTime: currentTime(),
          label: 'Break',
        ));
        workSincBreak = 0;
      }

      final taskStart = currentTime();
      advance(task.durationMinutes);
      blocks.add(ScheduleBlock(
        id: 'block_${blockId++}',
        type: 'task',
        task: task,
        startTime: taskStart,
        endTime: currentTime(),
        aiReason: 'Scheduled based on ${task.priority} priority.',
      ));
      workSincBreak += task.durationMinutes;

      // 5-minute buffer between tasks
      advance(5);
    }

    return blocks;
  }
}
