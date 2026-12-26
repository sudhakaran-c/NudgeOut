import 'package:material_ui/material_ui.dart';

import '../models/nudge_models.dart';
import '../state/nudge_controller.dart';
import '../theme/nudge_theme.dart';

/// A clear 14-day summary of completed and pending tasks.
class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key, required this.controller});

  final NudgeController controller;

  @override
  Widget build(BuildContext context) {
    final dates = controller.recentDates();
    final reports = controller.recentReports;
    final activeReports = reports.where((report) => report.hasTasks).toList();
    final totalCompleted = activeReports.fold<int>(
      0,
      (sum, report) => sum + report.completedCount,
    );
    final totalPending = activeReports.fold<int>(
      0,
      (sum, report) => sum + report.pendingCount,
    );
    final totalTasks = totalCompleted + totalPending;
    final allDoneDays = activeReports.where((r) => r.allCompleted).length;
    final rate = totalTasks == 0
        ? 0
        : (totalCompleted / totalTasks * 100).round();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        const Text(
          'Progress Report',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            color: NudgeTheme.ink,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'A simple look at the last 14 days. Completed, pending, done.',
          style: TextStyle(fontSize: 13, color: NudgeTheme.mutedInk),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                label: 'Completed',
                value: '$totalCompleted',
                accent: NudgeTheme.graphite,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricCard(
                label: 'Pending',
                value: '$totalPending',
                accent: NudgeTheme.ochre,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricCard(
                label: 'All-clear days',
                value: activeReports.isEmpty
                    ? '0'
                    : '$allDoneDays/${activeReports.length}',
                accent: NudgeTheme.sage,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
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
                const SizedBox(height: 14),
                Row(
                  children: [
                    for (var i = 0; i < dates.length; i++) ...[
                      if (i > 0) const SizedBox(width: 4),
                      Expanded(
                        child: _DayBar(
                          dayNumber: '${dates[i].day}',
                          report: reports[i],
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 14),
                const Row(
                  children: [
                    _LegendItem(color: NudgeTheme.graphite, label: 'All done'),
                    SizedBox(width: 14),
                    _LegendItem(color: NudgeTheme.ochre, label: 'Partial'),
                    SizedBox(width: 14),
                    _LegendItem(color: NudgeTheme.emberSoft, label: 'No tasks'),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '14-Day Summary',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: NudgeTheme.ink,
                  ),
                ),
                const SizedBox(height: 12),
                _SummaryRow(
                  label: 'Days with tasks',
                  value: '${activeReports.length}',
                ),
                const SizedBox(height: 8),
                _SummaryRow(
                  label: 'Days where everything was completed',
                  value: '$allDoneDays',
                ),
                const SizedBox(height: 8),
                _SummaryRow(label: 'Tasks completed', value: '$totalCompleted'),
                const SizedBox(height: 8),
                _SummaryRow(label: 'Tasks pending', value: '$totalPending'),
                const Divider(height: 24, color: NudgeTheme.border),
                Text(
                  totalTasks == 0
                      ? 'Add tasks on the Today tab to start your report.'
                      : 'Overall completion rate: $rate%',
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
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: accent,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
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

class _DayBar extends StatelessWidget {
  const _DayBar({required this.dayNumber, required this.report});

  final String dayNumber;
  final DayReport report;

  @override
  Widget build(BuildContext context) {
    final Color fillColor;
    if (report.allCompleted) {
      fillColor = NudgeTheme.graphite;
    } else if (report.hasTasks) {
      fillColor = NudgeTheme.ochre;
    } else {
      fillColor = NudgeTheme.emberSoft;
    }
    final fillFactor = report.hasTasks
        ? report.completionRate.clamp(0.2, 1.0).toDouble()
        : 1.0;

    return Column(
      children: [
        Container(
          height: 30,
          decoration: BoxDecoration(
            color: report.hasTasks ? NudgeTheme.canvas : NudgeTheme.emberSoft,
            borderRadius: BorderRadius.circular(7),
            border: Border.all(color: NudgeTheme.border),
          ),
          alignment: Alignment.bottomCenter,
          child: FractionallySizedBox(
            heightFactor: fillFactor,
            child: Container(
              decoration: BoxDecoration(
                color: fillColor,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          dayNumber,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: NudgeTheme.mutedInk,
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
            border: Border.all(color: NudgeTheme.border),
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

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 13, color: NudgeTheme.mutedInk),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: NudgeTheme.ink,
          ),
        ),
      ],
    );
  }
}
