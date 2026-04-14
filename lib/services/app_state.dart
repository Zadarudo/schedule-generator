import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/task.dart';
import '../models/schedule_block.dart';
import '../models/user_preferences.dart';
import '../services/ai_schedule_service.dart';
import '../services/storage_service.dart';

enum GenerationState { idle, generating, done, error }

class AppState extends ChangeNotifier {
  final StorageService _storage = StorageService();
  final AiScheduleService _aiService = AiScheduleService();
  final _uuid = const Uuid();

  List<Task> _tasks = [];
  List<ScheduleBlock> _schedule = [];
  UserPreferences _prefs = const UserPreferences();
  GenerationState _generationState = GenerationState.idle;
  String? _errorMessage;
  DateTime _selectedDate = DateTime.now();

  // ── Getters ────────────────────────────────────────────

  List<Task> get tasks => List.unmodifiable(_tasks);
  List<ScheduleBlock> get schedule => List.unmodifiable(_schedule);
  UserPreferences get prefs => _prefs;
  GenerationState get generationState => _generationState;
  String? get errorMessage => _errorMessage;
  DateTime get selectedDate => _selectedDate;

  bool get isGenerating => _generationState == GenerationState.generating;
  bool get hasSchedule => _schedule.isNotEmpty;

  int get totalFocusMinutes =>
      _tasks.fold(0, (sum, t) => sum + t.durationMinutes);

  int get breakCount =>
      _schedule.where((b) => b.type == 'break').length;

  // ── Init ───────────────────────────────────────────────

  Future<void> init() async {
    _tasks = await _storage.loadTasks();
    _prefs = await _storage.loadPreferences();
    notifyListeners();
  }

  // ── Tasks ──────────────────────────────────────────────

  Future<void> addTask({
    required String name,
    required int durationMinutes,
    required String priority,
    String? deadline,
    String? notes,
  }) async {
    final task = Task(
      id: _uuid.v4(),
      name: name,
      durationMinutes: durationMinutes,
      priority: priority,
      deadline: deadline?.isEmpty == true ? null : deadline,
      notes: notes?.isEmpty == true ? null : notes,
    );
    await _storage.addTask(task, _tasks);
    notifyListeners();
  }

  Future<void> removeTask(String id) async {
    await _storage.removeTask(id, _tasks);
    notifyListeners();
  }

  Future<void> toggleTaskComplete(String id) async {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx == -1) return;
    _tasks[idx] = _tasks[idx].copyWith(isCompleted: !_tasks[idx].isCompleted);
    await _storage.saveTasks(_tasks);
    notifyListeners();
  }

  // ── Schedule Generation ────────────────────────────────

  Future<void> generateSchedule() async {
    if (_tasks.isEmpty) return;

    _generationState = GenerationState.generating;
    _errorMessage = null;
    notifyListeners();

    try {
      final blocks = await _aiService.generateSchedule(
        tasks: _tasks.where((t) => !t.isCompleted).toList(),
        prefs: _prefs,
        targetDate: _selectedDate,
      );
      _schedule = blocks;
      _generationState = GenerationState.done;
    } catch (e) {
      _errorMessage = 'Failed to generate schedule. Please try again.';
      _generationState = GenerationState.error;
    }

    notifyListeners();
  }

  void clearSchedule() {
    _schedule = [];
    _generationState = GenerationState.idle;
    notifyListeners();
  }

  void setSelectedDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  // ── Preferences ────────────────────────────────────────

  Future<void> updatePreferences(UserPreferences updated) async {
    _prefs = updated;
    await _storage.savePreferences(_prefs);
    notifyListeners();
  }
}
