import 'package:flutter/foundation.dart';

/// Represents the honest daily check-in state for a commitment.
enum CheckInStatus {
  pending,
  completed,
  missed,
}

/// A single, non-negotiable daily action the user is focusing on.
@immutable
class DailyCommitment {
  const DailyCommitment({
    required this.id,
    required this.title,
    required this.whyItMatters,
    required this.durationMinutes,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String whyItMatters;
  final int durationMinutes;
  final DateTime createdAt;

  DailyCommitment copyWith({
    String? id,
    String? title,
    String? whyItMatters,
    int? durationMinutes,
    DateTime? createdAt,
  }) {
    return DailyCommitment(
      id: id ?? this.id,
      title: title ?? this.title,
      whyItMatters: whyItMatters ?? this.whyItMatters,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

/// An individual day's check-in record, editable honestly at any time.
@immutable
class CheckInEntry {
  const CheckInEntry({
    required this.dateKey,
    required this.commitmentId,
    required this.commitmentTitle,
    required this.status,
    this.note = '',
    required this.updatedAt,
  });

  final String dateKey;
  final String commitmentId;
  final String commitmentTitle;
  final CheckInStatus status;
  final String note;
  final DateTime updatedAt;

  CheckInEntry copyWith({
    String? dateKey,
    String? commitmentId,
    String? commitmentTitle,
    CheckInStatus? status,
    String? note,
    DateTime? updatedAt,
  }) {
    return CheckInEntry(
      dateKey: dateKey ?? this.dateKey,
      commitmentId: commitmentId ?? this.commitmentId,
      commitmentTitle: commitmentTitle ?? this.commitmentTitle,
      status: status ?? this.status,
      note: note ?? this.note,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Computed momentum metrics for the user's consistency overview.
@immutable
class MomentumSummary {
  const MomentumSummary({
    required this.currentStreak,
    required this.bestStreak,
    required this.completedLast14Days,
    required this.missedLast14Days,
    required this.consistencyRate,
    required this.momentumLabel,
    required this.accountabilityMessage,
  });

  final int currentStreak;
  final int bestStreak;
  final int completedLast14Days;
  final int missedLast14Days;
  final double consistencyRate;
  final String momentumLabel;
  final String accountabilityMessage;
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
