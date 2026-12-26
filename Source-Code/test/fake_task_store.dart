import 'package:nudge_out/data/task_store.dart';
import 'package:nudge_out/models/nudge_models.dart';

class FakeTaskStore implements TaskStore {
  Map<String, List<DailyTask>> days = {};
  int writeCount = 0;

  @override
  Future<Map<String, List<DailyTask>>> readDays() async {
    return {
      for (final entry in days.entries)
        entry.key: List<DailyTask>.from(entry.value),
    };
  }

  @override
  Future<void> writeDays(Map<String, List<DailyTask>> days) async {
    writeCount++;
    this.days = {
      for (final entry in days.entries)
        entry.key: List<DailyTask>.from(entry.value),
    };
  }
}
