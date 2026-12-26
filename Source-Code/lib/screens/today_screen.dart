import 'package:material_ui/material_ui.dart';

import '../models/nudge_models.dart';
import '../state/nudge_controller.dart';
import '../theme/nudge_theme.dart';

/// Today's simple checklist and end-of-day report.
class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key, required this.controller});

  final NudgeController controller;

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  final _taskController = TextEditingController();

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  Future<void> _addTask() async {
    final title = _taskController.text.trim();
    if (title.isEmpty) {
      return;
    }
    _taskController.clear();
    await widget.controller.addTask(title);
  }

  @override
  Widget build(BuildContext context) {
    final report = widget.controller.todayReport;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _formatFriendlyDate(widget.controller.currentDate),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: NudgeTheme.mutedInk,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    "Today's Tasks",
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
            _ProgressPill(report: report),
          ],
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('new_task_field'),
                    controller: _taskController,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _addTask(),
                    decoration: InputDecoration(
                      labelText: 'Add a task for today',
                      hintText: 'e.g. Study, Gym, Editing, College',
                      prefixIcon: const Icon(Icons.add_task_rounded),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: NudgeTheme.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: NudgeTheme.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: NudgeTheme.graphite,
                          width: 1.6,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  height: 56,
                  child: FilledButton(
                    key: const Key('add_task_button'),
                    onPressed: _addTask,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                    ),
                    child: const Text('Add'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        if (!report.hasTasks)
          const _EmptyTasksCard()
        else ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'CHECKLIST',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                  color: NudgeTheme.mutedInk,
                ),
              ),
              Text(
                '${report.pendingCount} pending',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: NudgeTheme.mutedInk,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final task in report.tasks) ...[
            _TaskTile(
              task: task,
              onToggle: () => widget.controller.toggleTask(task.id),
              onDelete: () => widget.controller.removeTask(task.id),
            ),
            const SizedBox(height: 10),
          ],
        ],
        const SizedBox(height: 8),
        _TodayReportCard(report: report),
      ],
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

class _ProgressPill extends StatelessWidget {
  const _ProgressPill({required this.report});

  final DayReport report;

  @override
  Widget build(BuildContext context) {
    final label = report.hasTasks
        ? '${report.completedCount}/${report.total} done'
        : '0 tasks';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: NudgeTheme.emberSoft,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: NudgeTheme.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.checklist_rounded,
            color: NudgeTheme.graphite,
            size: 18,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: NudgeTheme.graphite,
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({
    required this.task,
    required this.onToggle,
    required this.onDelete,
  });

  final DailyTask task;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: task.isCompleted ? const Color(0xFFF8F9FA) : NudgeTheme.surface,
      child: CheckboxListTile(
        key: Key('task_tile_${task.id}'),
        value: task.isCompleted,
        onChanged: (_) => onToggle(),
        controlAffinity: ListTileControlAffinity.leading,
        activeColor: NudgeTheme.graphite,
        checkColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          task.title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: task.isCompleted ? NudgeTheme.mutedInk : NudgeTheme.ink,
            decoration: task.isCompleted
                ? TextDecoration.lineThrough
                : TextDecoration.none,
            decorationColor: NudgeTheme.mutedInk,
          ),
        ),
        subtitle: Text(
          task.isCompleted ? 'Done' : 'Pending',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: task.isCompleted ? NudgeTheme.sage : NudgeTheme.ochre,
          ),
        ),
        secondary: IconButton(
          key: Key('delete_task_${task.id}'),
          tooltip: 'Delete task',
          onPressed: onDelete,
          icon: const Icon(Icons.close_rounded, size: 18),
          color: NudgeTheme.mutedInk,
        ),
      ),
    );
  }
}

class _EmptyTasksCard extends StatelessWidget {
  const _EmptyTasksCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: NudgeTheme.emberSoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.playlist_add_check_rounded,
                color: NudgeTheme.graphite,
                size: 26,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'No tasks for today yet',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: NudgeTheme.ink,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Add the tasks you want to finish today, then tick them off at the end of the day.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: NudgeTheme.mutedInk,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TodayReportCard extends StatelessWidget {
  const _TodayReportCard({required this.report});

  final DayReport report;

  @override
  Widget build(BuildContext context) {
    final allDone = report.allCompleted;
    final pendingText = report.pendingTasks.isEmpty
        ? 'Nothing'
        : report.pendingTitles;

    return Card(
      key: const Key('today_report'),
      color: allDone ? NudgeTheme.sageSoft : NudgeTheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: allDone ? NudgeTheme.surface : NudgeTheme.emberSoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    allDone
                        ? Icons.task_alt_rounded
                        : Icons.pending_actions_rounded,
                    size: 20,
                    color: NudgeTheme.graphite,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  "Today's Report",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: NudgeTheme.ink,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (!report.hasTasks) ...[
              const Text(
                'No tasks added today.',
                style: TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: NudgeTheme.mutedInk,
                ),
              ),
            ] else ...[
              Text(
                allDone
                    ? 'All tasks completed.'
                    : 'Not everything is done yet.',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                  color: NudgeTheme.ink,
                ),
              ),
              const SizedBox(height: 10),
              _ReportLine(
                label: 'All tasks completed',
                value: allDone ? 'Yes' : 'No',
              ),
              const SizedBox(height: 6),
              _ReportLine(
                label: 'Completed',
                value: '${report.completedCount} of ${report.total}',
              ),
              const SizedBox(height: 6),
              _ReportLine(label: 'Pending', value: pendingText),
            ],
          ],
        ),
      ),
    );
  }
}

class _ReportLine extends StatelessWidget {
  const _ReportLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 142,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: NudgeTheme.mutedInk,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: NudgeTheme.ink,
            ),
          ),
        ),
      ],
    );
  }
}
