import 'package:material_ui/material_ui.dart';

import '../models/nudge_models.dart';
import '../state/nudge_controller.dart';
import '../theme/nudge_theme.dart';

/// A simple day-by-day report of completed and pending tasks.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.controller});

  final NudgeController controller;

  @override
  Widget build(BuildContext context) {
    final dates = controller.recentDates();
    final reports = controller.recentReports;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        const Text(
          'Daily Reports',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            color: NudgeTheme.ink,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Last 14 days — see what was completed and what was left pending.',
          style: TextStyle(fontSize: 13, color: NudgeTheme.mutedInk),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < reports.length; i++) ...[
          _DayReportCard(
            date: dates[i],
            report: reports[i],
            title: _dayTitle(dates[i], i),
            showDate: i > 1,
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  String _dayTitle(DateTime date, int index) {
    if (index == 0) return 'Today';
    if (index == 1) return 'Yesterday';
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return weekdays[date.weekday - 1];
  }
}

class _DayReportCard extends StatelessWidget {
  const _DayReportCard({
    required this.date,
    required this.report,
    required this.title,
    required this.showDate,
  });

  final DateTime date;
  final DayReport report;
  final String title;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final hasTasks = report.hasTasks;
    final completedTitles = report.completedTasks
        .map((task) => task.title)
        .join(', ');
    final pendingTitles = report.pendingTasks.isEmpty
        ? 'Nothing'
        : report.pendingTitles;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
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
                      if (showDate)
                        Text(
                          _shortDate(date),
                          style: const TextStyle(
                            fontSize: 12,
                            color: NudgeTheme.mutedInk,
                          ),
                        ),
                    ],
                  ),
                ),
                _StatusBadge(report: report),
              ],
            ),
            if (!hasTasks)
              const Padding(
                padding: EdgeInsets.only(top: 10),
                child: Text(
                  'No tasks were added for this day.',
                  style: TextStyle(fontSize: 13, color: NudgeTheme.mutedInk),
                ),
              )
            else ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: report.completionRate,
                  minHeight: 6,
                  backgroundColor: NudgeTheme.emberSoft,
                  color: NudgeTheme.graphite,
                ),
              ),
              const SizedBox(height: 12),
              _InfoRow(
                label: 'All completed',
                value: report.allCompleted ? 'Yes' : 'No',
              ),
              const SizedBox(height: 6),
              _InfoRow(
                label: 'Completed (${report.completedCount})',
                value: completedTitles.isEmpty ? 'None' : completedTitles,
              ),
              const SizedBox(height: 6),
              _InfoRow(
                label: 'Pending (${report.pendingCount})',
                value: pendingTitles,
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _shortDate(DateTime d) {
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
    return '${months[d.month - 1]} ${d.day}, ${d.year}';
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.report});

  final DayReport report;

  @override
  Widget build(BuildContext context) {
    final (label, bg) = !report.hasTasks
        ? ('No tasks', NudgeTheme.canvas)
        : report.allCompleted
        ? ('All done', NudgeTheme.sageSoft)
        : (
            '${report.completedCount}/${report.total} done',
            NudgeTheme.ochreSoft,
          );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: NudgeTheme.border),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: NudgeTheme.graphite,
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: NudgeTheme.mutedInk,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              height: 1.35,
              color: NudgeTheme.ink,
            ),
          ),
        ),
      ],
    );
  }
}
