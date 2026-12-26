import 'package:material_ui/material_ui.dart';
import '../models/nudge_models.dart';
import '../state/nudge_controller.dart';
import '../theme/nudge_theme.dart';
import '../widgets/check_in_sheet.dart';

/// Primary screen: one non-negotiable action, friction-free check-in, and streak.
class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.controller,
  });

  final NudgeController controller;

  @override
  Widget build(BuildContext context) {
    final commitment = controller.activeCommitment;
    final todayEntry = controller.todayEntry;
    final summary = controller.summary;
    final isCompleted = todayEntry.status == CheckInStatus.completed;
    final isMissed = todayEntry.status == CheckInStatus.missed;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        // Top status & streak row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _formatFriendlyDate(controller.currentDate),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: NudgeTheme.mutedInk,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'One Action Today',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                      color: NudgeTheme.ink,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: NudgeTheme.emberSoft,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: NudgeTheme.ember.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.local_fire_department_rounded,
                    color: NudgeTheme.ember,
                    size: 18,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${summary.currentStreak}d streak',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: NudgeTheme.ember,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Hero Single-Action Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: NudgeTheme.canvas,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: NudgeTheme.border),
                      ),
                      child: Text(
                        '${commitment.durationMinutes} MIN · NON-NEGOTIABLE',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                          color: NudgeTheme.mutedInk,
                        ),
                      ),
                    ),
                    const Spacer(),
                    _StatusBadge(status: todayEntry.status),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  commitment.title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                    color: NudgeTheme.ink,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  commitment.whyItMatters,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    color: NudgeTheme.mutedInk,
                  ),
                ),
                if (todayEntry.note.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: NudgeTheme.canvas,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '"${todayEntry.note}"',
                      style: const TextStyle(
                        fontSize: 13,
                        fontStyle: FontStyle.italic,
                        color: NudgeTheme.ink,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                if (!isCompleted && !isMissed) ...[
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () =>
                          controller.markToday(CheckInStatus.completed),
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('I Did It Today'),
                      style: FilledButton.styleFrom(
                        backgroundColor: NudgeTheme.ember,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          controller.markToday(CheckInStatus.missed),
                      icon: const Icon(Icons.close_rounded, size: 18),
                      label: const Text('Log as Missed Honestly'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: NudgeTheme.mutedInk,
                        side: const BorderSide(color: NudgeTheme.border),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ] else ...[
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _openEditSheet(context, todayEntry),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('Update Entry or Add Note'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: NudgeTheme.ink,
                        side: const BorderSide(color: NudgeTheme.border),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Gentle Daily Accountability Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: NudgeTheme.sageSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.bolt_rounded,
                    color: NudgeTheme.sage,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        summary.momentumLabel,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: NudgeTheme.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        summary.accountabilityMessage,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: NudgeTheme.mutedInk,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Change single focus action
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () {
              showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                backgroundColor: NudgeTheme.surface,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                builder: (_) => CommitmentPickerSheet(controller: controller),
              );
            },
            icon: const Icon(Icons.swap_horiz_rounded, size: 18),
            label: const Text('Switch or Edit Daily Commitment'),
          ),
        ),
      ],
    );
  }

  void _openEditSheet(BuildContext context, CheckInEntry entry) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: NudgeTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => CheckInEditSheet(
        dateLabel: 'Today',
        dateKey: entry.dateKey,
        initialStatus: entry.status,
        initialNote: entry.note,
        onSave: (status, note) =>
            controller.updateEntry(entry.dateKey, status, note: note),
      ),
    );
  }

  String _formatFriendlyDate(DateTime date) {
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
    return '${weekdays[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}';
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final CheckInStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = switch (status) {
      CheckInStatus.completed => ('Done', NudgeTheme.sageSoft, NudgeTheme.sage),
      CheckInStatus.missed => ('Missed', NudgeTheme.ochreSoft, NudgeTheme.ochre),
      CheckInStatus.pending => ('Pending', NudgeTheme.canvas, NudgeTheme.mutedInk),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}
