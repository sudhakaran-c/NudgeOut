import 'package:flutter_test/flutter_test.dart';
import 'package:nudge_out/main.dart';
import 'package:nudge_out/models/nudge_models.dart';
import 'package:nudge_out/state/nudge_controller.dart';

void main() {
  group('NudgeController', () {
    test('computes streak and updates honestly when marking today', () {
      final controller = NudgeController(
        now: DateTime(2026, 12, 26),
        seedSampleData: true,
      );

      // Seeded data has 6 consecutive days ending yesterday.
      expect(controller.summary.currentStreak, 6);
      expect(controller.todayEntry.status, CheckInStatus.pending);

      // Completing today extends the streak to 7.
      controller.markToday(CheckInStatus.completed, note: 'Got outside early.');
      expect(controller.summary.currentStreak, 7);
      expect(controller.todayEntry.status, CheckInStatus.completed);
      expect(controller.todayEntry.note, 'Got outside early.');

      // Updating today honestly to missed resets current streak to 0.
      controller.markToday(CheckInStatus.missed, note: 'Skipped today.');
      expect(controller.summary.currentStreak, 0);
      expect(controller.todayEntry.status, CheckInStatus.missed);
    });

    test('creates and activates a new single commitment', () {
      final controller = NudgeController(
        now: DateTime(2026, 12, 26),
        seedSampleData: false,
      );

      controller.createAndActivateCommitment(
        title: 'Write 100 words',
        whyItMatters: 'Builds daily creative momentum.',
        durationMinutes: 15,
      );

      expect(controller.activeCommitment.title, 'Write 100 words');
      expect(controller.activeCommitment.durationMinutes, 15);
    });
  });

  group('NudgeOutApp UI', () {
    testWidgets('shows Today action, logs completion, and switches tabs', (
      tester,
    ) async {
      final controller = NudgeController(
        now: DateTime(2026, 12, 26),
        seedSampleData: true,
      );

      await tester.pumpWidget(NudgeOutApp(controller: controller));

      expect(find.text('NudgeOut'), findsOneWidget);
      expect(find.text('One Action Today'), findsOneWidget);
      expect(find.text('Step outside for a 10-minute walk'), findsOneWidget);
      expect(find.text('6d streak'), findsOneWidget);

      // Tap friction-free check-in button
      await tester.tap(find.text('I Did It Today'));
      await tester.pumpAndSettle();

      expect(find.text('Done'), findsOneWidget);
      expect(find.text('7d streak'), findsOneWidget);

      // Navigate to Log tab
      await tester.tap(find.text('Log'));
      await tester.pumpAndSettle();
      expect(find.text('Honest Check-In Log'), findsOneWidget);

      // Navigate to Momentum tab
      await tester.tap(find.text('Momentum'));
      await tester.pumpAndSettle();
      expect(find.text('Daily Momentum'), findsOneWidget);
      expect(find.text('Current Streak'), findsOneWidget);
    });
  });
}
