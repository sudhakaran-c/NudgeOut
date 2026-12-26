import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/nudge_models.dart';

abstract class TaskStore {
  Future<Map<String, List<DailyTask>>> readDays();

  Future<void> writeDays(Map<String, List<DailyTask>> days);
}

class SharedPreferencesTaskStore implements TaskStore {
  static const String storageKey = 'nudgeout.tasks.v1';

  @override
  Future<Map<String, List<DailyTask>>> readDays() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(storageKey);
      if (raw == null || raw.isEmpty) {
        return {};
      }
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return {};
      }
      final days = <String, List<DailyTask>>{};
      for (final entry in decoded.entries) {
        final value = entry.value;
        if (value is! List) {
          continue;
        }
        final tasks = <DailyTask>[];
        for (final item in value) {
          if (item is Map) {
            try {
              tasks.add(DailyTask.fromJson(Map<String, dynamic>.from(item)));
            } catch (_) {
              // Skip malformed tasks while loading the rest of the day.
            }
          }
        }
        if (tasks.isNotEmpty) {
          days[entry.key] = tasks;
        }
      }
      return days;
    } catch (_) {
      return {};
    }
  }

  @override
  Future<void> writeDays(Map<String, List<DailyTask>> days) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = {
      for (final entry in days.entries)
        if (entry.value.isNotEmpty)
          entry.key: entry.value.map((task) => task.toJson()).toList(),
    };
    await prefs.setString(storageKey, jsonEncode(encoded));
  }
}
