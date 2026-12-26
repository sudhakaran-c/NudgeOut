import 'package:material_ui/material_ui.dart';
import '../models/nudge_models.dart';
import '../state/nudge_controller.dart';
import '../theme/nudge_theme.dart';

/// Bottom sheet for logging or honestly updating a day's check-in entry.
class CheckInEditSheet extends StatefulWidget {
  const CheckInEditSheet({
    super.key,
    required this.dateLabel,
    required this.dateKey,
    required this.initialStatus,
    required this.initialNote,
    required this.onSave,
  });

  final String dateLabel;
  final String dateKey;
  final CheckInStatus initialStatus;
  final String initialNote;
  final void Function(CheckInStatus status, String note) onSave;

  @override
  State<CheckInEditSheet> createState() => _CheckInEditSheetState();
}

class _CheckInEditSheetState extends State<CheckInEditSheet> {
  late CheckInStatus _status;
  late TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _status = widget.initialStatus;
    _noteController = TextEditingController(text: widget.initialNote);
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Honest Check-In · ${widget.dateLabel}',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: NudgeTheme.ink,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Update how this day actually went. Honesty builds real consistency.',
            style: TextStyle(fontSize: 13, color: NudgeTheme.mutedInk),
          ),
          const SizedBox(height: 16),
          SegmentedButton<CheckInStatus>(
            segments: const [
              ButtonSegment(
                value: CheckInStatus.completed,
                label: Text('Completed'),
                icon: Icon(Icons.check_circle_outline, size: 18),
              ),
              ButtonSegment(
                value: CheckInStatus.missed,
                label: Text('Missed'),
                icon: Icon(Icons.close_rounded, size: 18),
              ),
              ButtonSegment(
                value: CheckInStatus.pending,
                label: Text('Unlogged'),
                icon: Icon(Icons.radio_button_unchecked, size: 18),
              ),
            ],
            selected: {_status},
            onSelectionChanged: (selection) {
              setState(() => _status = selection.first);
            },
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _noteController,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: 'Quick honest note (optional)',
              hintText: 'e.g. Did 5 mins instead of 10, or got distracted',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                widget.onSave(_status, _noteController.text.trim());
                Navigator.of(context).pop();
              },
              style: FilledButton.styleFrom(
                backgroundColor: NudgeTheme.ember,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Save Entry',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet to switch or create the single active daily commitment.
class CommitmentPickerSheet extends StatefulWidget {
  const CommitmentPickerSheet({
    super.key,
    required this.controller,
  });

  final NudgeController controller;

  @override
  State<CommitmentPickerSheet> createState() => _CommitmentPickerSheetState();
}

class _CommitmentPickerSheetState extends State<CommitmentPickerSheet> {
  final _titleController = TextEditingController();
  final _whyController = TextEditingController();
  int _minutes = 10;
  bool _creating = false;

  @override
  void dispose() {
    _titleController.dispose();
    _whyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final activeId = widget.controller.activeCommitment.id;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'One Active Commitment',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: NudgeTheme.ink,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => setState(() => _creating = !_creating),
                  icon: Icon(_creating ? Icons.list : Icons.add, size: 18),
                  label: Text(_creating ? 'Choose Existing' : 'New Action'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'NudgeOut keeps you focused on one non-negotiable action at a time.',
              style: TextStyle(fontSize: 13, color: NudgeTheme.mutedInk),
            ),
            const SizedBox(height: 16),
            if (_creating) ...[
              TextField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Daily action',
                  hintText: 'e.g. Write 100 words before noon',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _whyController,
                decoration: InputDecoration(
                  labelText: 'Why it matters (optional)',
                  hintText: 'e.g. Builds momentum before meetings start',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text(
                    'Time needed:',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: NudgeTheme.ink,
                    ),
                  ),
                  const SizedBox(width: 12),
                  for (final m in [5, 10, 15, 20])
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text('${m}m'),
                        selected: _minutes == m,
                        onSelected: (_) => setState(() => _minutes = m),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    if (_titleController.text.trim().isEmpty) return;
                    widget.controller.createAndActivateCommitment(
                      title: _titleController.text,
                      whyItMatters: _whyController.text,
                      durationMinutes: _minutes,
                    );
                    Navigator.of(context).pop();
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: NudgeTheme.ember,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Set as My Focus',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ] else ...[
              for (final commitment in widget.controller.commitments)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: commitment.id == activeId
                            ? NudgeTheme.ember
                            : NudgeTheme.border,
                      ),
                    ),
                    tileColor: commitment.id == activeId
                        ? NudgeTheme.emberSoft
                        : NudgeTheme.surface,
                    title: Text(
                      commitment.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: NudgeTheme.ink,
                      ),
                    ),
                    subtitle: Text(
                      '${commitment.durationMinutes} min · ${commitment.whyItMatters}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: commitment.id == activeId
                        ? const Icon(Icons.check_circle, color: NudgeTheme.ember)
                        : const Icon(Icons.chevron_right),
                    onTap: () {
                      widget.controller.switchCommitment(commitment.id);
                      Navigator.of(context).pop();
                    },
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
