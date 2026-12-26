import 'package:flutter/foundation.dart';

import '../data/task_store.dart';
import '../models/nudge_models.dart';

/// Manages simple daily task checklists and their end-of-day reports.
class NudgeController extends ChangeNotifier {
  NudgeController({TaskStore? store, DateTime? now})
    : _store = store ?? SharedPreferencesTaskStore(),
      _clock = now;

  final TaskStore _store;
  final DateTime? _clock;
  final Map<String, List<DailyTask>> _days = {};
  bool _initialized = false;
  int _idCounter = 0;

  bool get isInitialized => _initialized;

  DateTime get currentDate {
    final base = _clock ?? DateTime.now();
    return DateTime(base.year, base.month, base.day);
  }

  String get todayKey => formatDateKey(currentDate);

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }
    final loaded = await _store.readDays();
    _days
      ..clear()
      ..addAll(
        loaded.map((key, tasks) => MapEntry(key, List<DailyTask>.from(tasks))),
      );
    _initialized = true;
    notifyListeners();
  }

  List<DailyTask> tasksForDate(String dateKey) {
    return List.unmodifiable(_days[dateKey] ?? const <DailyTask>[]);
  }

  List<DailyTask> get todayTasks => tasksForDate(todayKey);

  DayReport reportForDate(String dateKey) {
    return DayReport(dateKey: dateKey, tasks: tasksForDate(dateKey));
  }

  DayReport get todayReport => reportForDate(todayKey);

  /// Returns the last [days] dates ending today, newest first.
  List<DateTime> recentDates({int days = 14}) {
    final today = currentDate;
    return List.generate(days, (i) => today.subtract(Duration(days: i)));
  }

  List<DayReport> get recentReports {
    return recentDates()
        .map((date) => reportForDate(formatDateKey(date)))
        .toList(growable: false);
  }

  Future<void> addTask(String title, {String? dateKey}) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      return;
    }
    final key = dateKey ?? todayKey;
    final list = _days.putIfAbsent(key, () => <DailyTask>[]);
    _idCounter++;
    list.add(
      DailyTask(
        id: 't-${DateTime.now().microsecondsSinceEpoch}-$_idCounter',
        title: trimmed,
      ),
    );
    notifyListeners();
    await _persist();
  }

  Future<void> toggleTask(String taskId, {String? dateKey}) async {
    final key = dateKey ?? todayKey;
    final list = _days[key];
    if (list == null) {
      return;
    }
    final index = list.indexWhere((task) => task.id == taskId);
    if (index == -1) {
      return;
    }
    list[index] = list[index].copyWith(isCompleted: !list[index].isCompleted);
    notifyListeners();
    await _persist();
  }

  Future<void> removeTask(String taskId, {String? dateKey}) async {
    final key = dateKey ?? todayKey;
    final list = _days[key];
    if (list == null) {
      return;
    }
    list.removeWhere((task) => task.id == taskId);
    if (list.isEmpty) {
      _days.remove(key);
    }
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() {
    return _store.writeDays(_days);
  }
}
