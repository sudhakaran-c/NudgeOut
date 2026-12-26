import 'package:material_ui/material_ui.dart';
import '../models/nudge_models.dart';
import '../state/nudge_controller.dart';
import '../theme/nudge_theme.dart';
import '../widgets/check_in_sheet.dart';

/// 14-day honest check-in log where any day can be updated without friction.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({
    super.key,
    required this.controller,
  });

  final NudgeController controller;

  @override
  Widget build(BuildContext context) {
    final dates = controller.recentDates(days: 14);
    final todayKey = controller.todayKey;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        const Text(
          'Honest Check-In Log',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            color: NudgeTheme.ink,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Tap any day to update missed or completed entries honestly.',
          style: TextStyle(fontSize: 13, color: NudgeTheme.mutedInk),
        ),
        const SizedBox(height: 16),
        for (int i = 0; i < dates.length; i++) ...[
          _DayLogTile(
            date: dates[i],
            isToday: formatDateKey(dates[i]) == todayKey,
            isYesterday: i == 1,
            entry: controller.entryForDate(formatDateKey(dates[i])),
            onTap: () {
              final key = formatDateKey(dates[i]);
              final existing = controller.entryForDate(key);
              final label = formatDateKey(dates[i]) == todayKey
                  ? 'Today'
                  : _shortDate(dates[i]);
              showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                backgroundColor: NudgeTheme.surface,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                builder: (_) => CheckInEditSheet(
                  dateLabel: label,
                  dateKey: key,
                  initialStatus: existing?.status ?? CheckInStatus.pending,
                  initialNote: existing?.note ?? '',
                  onSave: (status, note) =>
                      controller.updateEntry(key, status, note: note),
                ),
              );
            },
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  String _shortDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}';
  }
}

class _DayLogTile extends StatelessWidget {
  const _DayLogTile({
    required this.date,
    required this.isToday,
    required this.isYesterday,
    required this.entry,
    required this.onTap,
  });

  final DateTime date;
  final bool isToday;
  final bool isYesterday;
  final CheckInEntry? entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final status = entry?.status ?? CheckInStatus.pending;
    final (icon, bg, fg, statusText) = switch (status) {
      CheckInStatus.completed => (
        Icons.check_circle_rounded,
        NudgeTheme.sageSoft,
        NudgeTheme.sage,
        'Completed',
      ),
      CheckInStatus.missed => (
        Icons.cancel_rounded,
        NudgeTheme.ochreSoft,
        NudgeTheme.ochre,
        'Missed',
      ),
      CheckInStatus.pending => (
        Icons.radio_button_unchecked_rounded,
        NudgeTheme.canvas,
        NudgeTheme.mutedInk,
        'Unlogged',
      ),
    };

    final title = isToday
        ? 'Today'
        : isYesterday
            ? 'Yesterday'
            : _weekdayAndDate(date);

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: fg, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: NudgeTheme.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      entry?.note.isNotEmpty == true
                          ? entry!.note
                          : 'Tap to log or add an honest note',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: entry?.note.isNotEmpty == true
                            ? NudgeTheme.ink
                            : NudgeTheme.mutedInk,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                statusText,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: NudgeTheme.mutedInk,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _weekdayAndDate(DateTime d) {
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${weekdays[d.weekday - 1]}, ${months[d.month - 1]} ${d.day}';
  }
}
