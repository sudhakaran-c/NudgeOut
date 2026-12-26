import 'package:flutter/foundation.dart';

/// A single task the user plans to complete on one day.
@immutable
class DailyTask {
  const DailyTask({
    required this.id,
    required this.title,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final bool isCompleted;

  DailyTask copyWith({String? title, bool? isCompleted}) {
    return DailyTask(
      id: id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'title': title, 'isCompleted': isCompleted};
  }

  factory DailyTask.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];
    final isCompleted = json['isCompleted'];
    if (id is! String ||
        title is! String ||
        isCompleted is! bool ||
        id.isEmpty ||
        title.isEmpty) {
      throw const FormatException('Invalid stored task');
    }
    return DailyTask(id: id, title: title, isCompleted: isCompleted);
  }
}

/// The end-of-day report for a single date.
@immutable
class DayReport {
  const DayReport({required this.dateKey, required this.tasks});

  final String dateKey;
  final List<DailyTask> tasks;

  int get total => tasks.length;
  int get completedCount => tasks.where((task) => task.isCompleted).length;
  int get pendingCount => total - completedCount;
  bool get hasTasks => total > 0;
  bool get allCompleted => hasTasks && pendingCount == 0;
  double get completionRate => total == 0 ? 0 : completedCount / total;

  List<DailyTask> get completedTasks =>
      List.unmodifiable(tasks.where((task) => task.isCompleted));

  List<DailyTask> get pendingTasks =>
      List.unmodifiable(tasks.where((task) => !task.isCompleted));

  String get pendingTitles => pendingTasks.map((task) => task.title).join(', ');
}

/// Formats a [DateTime] as a canonical `YYYY-MM-DD` key.
String formatDateKey(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Parses a canonical `YYYY-MM-DD` key into a local [DateTime].
DateTime parseDateKey(String key) {
  final parts = key.split('-');
  return DateTime(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}
