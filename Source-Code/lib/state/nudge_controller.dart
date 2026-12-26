import 'package:flutter/foundation.dart';
import '../models/nudge_models.dart';

/// Manages the single active daily commitment, check-in history, and streak math.
class NudgeController extends ChangeNotifier {
  NudgeController({
    DateTime? now,
    bool seedSampleData = true,
  }) : _clock = now {
    if (seedSampleData) {
      _seedInitialData();
    } else {
      final today = currentDate;
      _commitments.add(
        DailyCommitment(
          id: 'c-1',
          title: 'Take a 10-minute brisk walk outside',
          whyItMatters: 'Breaks inertia and gets you out of your comfort zone.',
          durationMinutes: 10,
          createdAt: today,
        ),
      );
      _activeCommitmentId = 'c-1';
    }
  }

  final DateTime? _clock;
  final List<DailyCommitment> _commitments = [];
  final Map<String, CheckInEntry> _entries = {};
  late String _activeCommitmentId;

  DateTime get currentDate {
    final base = _clock ?? DateTime.now();
    return DateTime(base.year, base.month, base.day);
  }

  String get todayKey => formatDateKey(currentDate);

  List<DailyCommitment> get commitments => List.unmodifiable(_commitments);

  DailyCommitment get activeCommitment =>
      _commitments.firstWhere((c) => c.id == _activeCommitmentId);

  CheckInEntry? entryForDate(String dateKey) => _entries[dateKey];

  CheckInEntry get todayEntry {
    return _entries[todayKey] ??
        CheckInEntry(
          dateKey: todayKey,
          commitmentId: activeCommitment.id,
          commitmentTitle: activeCommitment.title,
          status: CheckInStatus.pending,
          updatedAt: currentDate,
        );
  }

  /// Returns the last [days] dates ending today, newest first.
  List<DateTime> recentDates({int days = 14}) {
    final today = currentDate;
    return List.generate(
      days,
      (i) => today.subtract(Duration(days: i)),
    );
  }

  /// Logs or updates today's check-in with zero friction.
  void markToday(CheckInStatus status, {String? note}) {
    updateEntry(todayKey, status, note: note);
  }

  /// Updates any day's entry honestly (completed, missed, or pending).
  void updateEntry(String dateKey, CheckInStatus status, {String? note}) {
    final existing = _entries[dateKey];
    _entries[dateKey] = CheckInEntry(
      dateKey: dateKey,
      commitmentId: existing?.commitmentId ?? activeCommitment.id,
      commitmentTitle: existing?.commitmentTitle ?? activeCommitment.title,
      status: status,
      note: note ?? existing?.note ?? '',
      updatedAt: DateTime.now(),
    );
    notifyListeners();
  }

  /// Creates a new single non-negotiable commitment and makes it active.
  void createAndActivateCommitment({
    required String title,
    required String whyItMatters,
    required int durationMinutes,
  }) {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) return;

    final id = 'c-${_commitments.length + 1}';
    final commitment = DailyCommitment(
      id: id,
      title: trimmedTitle,
      whyItMatters: whyItMatters.trim().isEmpty
          ? 'One small step outside your comfort zone.'
          : whyItMatters.trim(),
      durationMinutes: durationMinutes.clamp(1, 120),
      createdAt: currentDate,
    );
    _commitments.insert(0, commitment);
    _activeCommitmentId = id;
    notifyListeners();
  }

  /// Switches focus to an existing commitment.
  void switchCommitment(String id) {
    if (_commitments.any((c) => c.id == id)) {
      _activeCommitmentId = id;
      notifyListeners();
    }
  }

  /// Computes current streak, best streak, and 14-day momentum metrics.
  MomentumSummary get summary {
    final today = currentDate;

    // Current streak: consecutive completed days ending today, or ending yesterday
    // if today is still pending.
    int currentStreak = 0;
    final todayStatus = _entries[todayKey]?.status ?? CheckInStatus.pending;
    int startOffset = todayStatus == CheckInStatus.completed ? 0 : 1;

    if (todayStatus != CheckInStatus.missed) {
      for (int i = startOffset; i < 365; i++) {
        final key = formatDateKey(today.subtract(Duration(days: i)));
        if (_entries[key]?.status == CheckInStatus.completed) {
          currentStreak++;
        } else {
          break;
        }
      }
    }

    // Best streak across all recorded entries.
    final sortedKeys = _entries.keys.toList()..sort();
    int bestStreak = 0;
    int running = 0;
    DateTime? prevDate;
    for (final key in sortedKeys) {
      final entry = _entries[key]!;
      final date = parseDateKey(key);
      if (entry.status == CheckInStatus.completed) {
        if (prevDate != null && date.difference(prevDate).inDays == 1) {
          running++;
        } else {
          running = 1;
        }
        if (running > bestStreak) bestStreak = running;
        prevDate = date;
      } else if (entry.status == CheckInStatus.missed) {
        running = 0;
        prevDate = date;
      }
    }

    // 14-day window stats.
    int completed14 = 0;
    int missed14 = 0;
    for (final d in recentDates(days: 14)) {
      final status = _entries[formatDateKey(d)]?.status;
      if (status == CheckInStatus.completed) completed14++;
      if (status == CheckInStatus.missed) missed14++;
    }
    final logged14 = completed14 + missed14;
    final rate = logged14 == 0 ? 0.0 : completed14 / logged14;

    final String label;
    final String message;
    if (currentStreak >= 5) {
      label = 'Strong Momentum';
      message =
          '$currentStreak days in a row. Keep the bar small and protect today\'s win.';
    } else if (currentStreak >= 1) {
      label = 'Building Steam';
      message =
          'You\'re moving. One honest check-in today keeps the streak alive.';
    } else if (todayStatus == CheckInStatus.missed) {
      label = 'Honest Reset';
      message =
          'You logged today honestly. Tomorrow is a clean slate—just one action.';
    } else {
      label = 'Ready for Day 1';
      message =
          'Discipline starts with one tiny, non-negotiable action right now.';
    }

    return MomentumSummary(
      currentStreak: currentStreak,
      bestStreak: bestStreak,
      completedLast14Days: completed14,
      missedLast14Days: missed14,
      consistencyRate: rate,
      momentumLabel: label,
      accountabilityMessage: message,
    );
  }

  void _seedInitialData() {
    final today = currentDate;
    final primary = DailyCommitment(
      id: 'c-1',
      title: 'Step outside for a 10-minute walk',
      whyItMatters: 'Breaks screen inertia and builds daily physical momentum.',
      durationMinutes: 10,
      createdAt: today.subtract(const Duration(days: 12)),
    );
    final secondary = DailyCommitment(
      id: 'c-2',
      title: 'Read 5 pages before checking social media',
      whyItMatters: 'Trains focus before passive scrolling takes over.',
      durationMinutes: 10,
      createdAt: today.subtract(const Duration(days: 12)),
    );
    _commitments.addAll([primary, secondary]);
    _activeCommitmentId = primary.id;

    // Seed 9 days of realistic history (with an honest miss 5 days ago).
    final pattern = <int, (CheckInStatus, String)>{
      9: (CheckInStatus.completed, 'Walked around the block after lunch.'),
      8: (CheckInStatus.completed, 'Did it even though it was drizzling.'),
      7: (CheckInStatus.missed, 'Stayed glued to desk all afternoon.'),
      6: (CheckInStatus.completed, 'Reset with a quick 10-min loop.'),
      5: (CheckInStatus.completed, 'No excuses—shoes on right at 5pm.'),
      4: (CheckInStatus.completed, 'Felt sluggish, walked anyway.'),
      3: (CheckInStatus.completed, 'Left phone in pocket the whole time.'),
      2: (CheckInStatus.completed, 'Easy win after dinner.'),
      1: (CheckInStatus.completed, 'Kept the streak alive before sunset.'),
    };

    for (final entry in pattern.entries) {
      final date = today.subtract(Duration(days: entry.key));
      final key = formatDateKey(date);
      _entries[key] = CheckInEntry(
        dateKey: key,
        commitmentId: primary.id,
        commitmentTitle: primary.title,
        status: entry.value.$1,
        note: entry.value.$2,
        updatedAt: date,
      );
    }
  }
}
