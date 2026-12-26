import 'package:material_ui/material_ui.dart';
import '../models/nudge_models.dart';
import '../state/nudge_controller.dart';
import '../theme/nudge_theme.dart';

/// Clear summary of daily momentum, streaks, and 14-day consistency.
class MomentumScreen extends StatelessWidget {
  const MomentumScreen({
    super.key,
    required this.controller,
  });

  final NudgeController controller;

  @override
  Widget build(BuildContext context) {
    final summary = controller.summary;
    final dates = controller.recentDates(days: 14).reversed.toList();
    final ratePercent = (summary.consistencyRate * 100).round();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        const Text(
          'Daily Momentum',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            color: NudgeTheme.ink,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Steady discipline over perfection. Every honest day counts.',
          style: TextStyle(fontSize: 13, color: NudgeTheme.mutedInk),
        ),
        const SizedBox(height: 18),

        // 3 key metrics
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                label: 'Current Streak',
                value: '${summary.currentStreak}d',
                accent: NudgeTheme.ember,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricCard(
                label: 'Best Streak',
                value: '${summary.bestStreak}d',
                accent: NudgeTheme.ink,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricCard(
                label: 'Consistency',
                value: '$ratePercent%',
                accent: NudgeTheme.sage,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // 14-day visual rhythm strip
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Last 14 Days',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: NudgeTheme.ink,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (int i = 0; i < dates.length; i++) ...[
                      if (i > 0) const SizedBox(width: 4),
                      Expanded(
                        child: _RhythmDot(
                          dayNumber: '${dates[i].day}',
                          status:
                              controller
                                  .entryForDate(formatDateKey(dates[i]))
                                  ?.status ??
                              CheckInStatus.pending,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: const [
                    _LegendItem(color: NudgeTheme.sage, label: 'Completed'),
                    SizedBox(width: 16),
                    _LegendItem(color: NudgeTheme.ochre, label: 'Missed'),
                    SizedBox(width: 16),
                    _LegendItem(color: NudgeTheme.border, label: 'Unlogged'),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Honest breakdown card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '14-Day Breakdown',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: NudgeTheme.ink,
                  ),
                ),
                const SizedBox(height: 12),
                _BreakdownRow(
                  label: 'Completed check-ins',
                  count: summary.completedLast14Days,
                  color: NudgeTheme.sage,
                ),
                const SizedBox(height: 8),
                _BreakdownRow(
                  label: 'Missed days (logged honestly)',
                  count: summary.missedLast14Days,
                  color: NudgeTheme.ochre,
                ),
                const Divider(height: 24, color: NudgeTheme.border),
                Text(
                  'Active focus: ${controller.activeCommitment.title}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: NudgeTheme.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.accent,
  });

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: accent,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: NudgeTheme.mutedInk,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RhythmDot extends StatelessWidget {
  const _RhythmDot({
    required this.dayNumber,
    required this.status,
  });

  final String dayNumber;
  final CheckInStatus status;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      CheckInStatus.completed => (NudgeTheme.sage, Colors.white),
      CheckInStatus.missed => (NudgeTheme.ochreSoft, NudgeTheme.ochre),
      CheckInStatus.pending => (NudgeTheme.canvas, NudgeTheme.mutedInk),
    };

    return Column(
      children: [
        Container(
          width: 18,
          height: 28,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(6),
            border: status == CheckInStatus.pending
                ? Border.all(color: NudgeTheme.border)
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            dayNumber,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: NudgeTheme.mutedInk),
        ),
      ],
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: NudgeTheme.mutedInk),
        ),
        Text(
          '$count',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}
