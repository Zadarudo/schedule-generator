import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';
import '../models/user_preferences.dart';

class StorageService {
  static const String _tasksKey = 'tasks';
  static const String _prefsKey = 'user_preferences';

  // ── Tasks ──────────────────────────────────────────────

  Future<List<Task>> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_tasksKey);
    if (jsonStr == null) return [];
    final List<dynamic> list = jsonDecode(jsonStr);
    return list.map((e) => Task.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveTasks(List<Task> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(tasks.map((t) => t.toJson()).toList());
    await prefs.setString(_tasksKey, jsonStr);
  }

  Future<void> addTask(Task task, List<Task> current) async {
    current.add(task);
    await saveTasks(current);
  }

  Future<void> removeTask(String id, List<Task> current) async {
    current.removeWhere((t) => t.id == id);
    await saveTasks(current);
  }

  Future<void> updateTask(Task updated, List<Task> current) async {
    final idx = current.indexWhere((t) => t.id == updated.id);
    if (idx != -1) current[idx] = updated;
    await saveTasks(current);
  }

  // ── Preferences ────────────────────────────────────────

  Future<UserPreferences> loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_prefsKey);
    if (jsonStr == null) return const UserPreferences();
    return UserPreferences.fromJson(
        jsonDecode(jsonStr) as Map<String, dynamic>);
  }

  Future<void> savePreferences(UserPreferences userPrefs) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, jsonEncode(userPrefs.toJson()));
  }
}
