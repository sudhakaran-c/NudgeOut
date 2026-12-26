import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge_out/main.dart';
import 'package:nudge_out/state/auth_controller.dart';
import 'package:nudge_out/state/nudge_controller.dart';

import 'fake_auth_store.dart';
import 'fake_biometric_service.dart';
import 'fake_task_store.dart';

Future<AuthController> _createSignedInAuth() async {
  final auth = AuthController(
    store: FakeAuthStore(),
    biometrics: FakeBiometricService(available: false),
    passwordIterations: 25,
  );
  await auth.initialize();
  await auth.createAccount(username: 'owner', password: 'secret123');
  return auth;
}

Future<NudgeController> _createController({
  DateTime? now,
  FakeTaskStore? store,
}) async {
  final controller = NudgeController(
    now: now ?? DateTime(2026, 12, 26),
    store: store ?? FakeTaskStore(),
  );
  await controller.initialize();
  return controller;
}

void main() {
  group('NudgeController', () {
    test('adds tasks, toggles completion, and builds a daily report', () async {
      final controller = await _createController();

      expect(controller.todayReport.hasTasks, isFalse);
      expect(controller.todayReport.allCompleted, isFalse);

      await controller.addTask('Study');
      await controller.addTask('Gym');
      await controller.addTask('   ');

      expect(controller.todayTasks.length, 2);
      expect(controller.todayReport.completedCount, 0);
      expect(controller.todayReport.pendingCount, 2);
      expect(controller.todayReport.pendingTitles, 'Study, Gym');
      expect(controller.todayReport.allCompleted, isFalse);

      final study = controller.todayTasks.first;
      await controller.toggleTask(study.id);

      expect(controller.todayReport.completedCount, 1);
      expect(controller.todayReport.pendingCount, 1);
      expect(controller.todayReport.pendingTitles, 'Gym');
      expect(controller.todayReport.allCompleted, isFalse);

      final gym = controller.todayTasks.last;
      await controller.toggleTask(gym.id);

      expect(controller.todayReport.completedCount, 2);
      expect(controller.todayReport.pendingCount, 0);
      expect(controller.todayReport.pendingTitles, isEmpty);
      expect(controller.todayReport.allCompleted, isTrue);
    });

    test('removes tasks and clears the day when empty', () async {
      final controller = await _createController();
      await controller.addTask('Editing');

      final id = controller.todayTasks.single.id;
      await controller.removeTask(id);

      expect(controller.todayTasks, isEmpty);
      expect(controller.todayReport.hasTasks, isFalse);
    });

    test('keeps reports for previous days separately', () async {
      final controller = await _createController();
      await controller.addTask('College', dateKey: '2026-12-25');
      final id = controller.tasksForDate('2026-12-25').single.id;
      await controller.toggleTask(id, dateKey: '2026-12-25');
      await controller.addTask('Study', dateKey: '2026-12-25');

      final previous = controller.reportForDate('2026-12-25');
      expect(previous.total, 2);
      expect(previous.completedCount, 1);
      expect(previous.pendingTitles, 'Study');
      expect(controller.todayReport.hasTasks, isFalse);
    });

    test('persists tasks and restores them on a cold start', () async {
      final store = FakeTaskStore();
      final first = await _createController(store: store);
      await first.addTask('Study');
      await first.addTask('Gym');
      await first.toggleTask(first.todayTasks.first.id);
      expect(store.writeCount, 3);

      final second = await _createController(store: store);

      expect(second.todayTasks.length, 2);
      expect(second.todayReport.completedCount, 1);
      expect(second.todayReport.pendingTitles, 'Gym');
      expect(second.todayTasks.first.isCompleted, isTrue);
    });
  });

  group('NudgeOutApp UI', () {
    testWidgets('adds tasks, tracks completion, and shows reports', (
      tester,
    ) async {
      final controller = await _createController();
      final auth = await _createSignedInAuth();

      await tester.pumpWidget(
        NudgeOutApp(controller: controller, authController: auth),
      );
      await tester.pumpAndSettle();

      expect(find.text('NudgeOut'), findsOneWidget);
      expect(find.text("Today's Tasks"), findsOneWidget);
      expect(find.text('No tasks for today yet'), findsOneWidget);
      expect(find.text('No tasks added today.'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('new_task_field')), 'Study');
      await tester.tap(find.byKey(const Key('add_task_button')));
      await tester.pumpAndSettle();
      expect(find.text('Study'), findsWidgets);
      expect(find.text('1 pending'), findsOneWidget);
      expect(find.text('Not everything is done yet.'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('new_task_field')), 'Gym');
      await tester.tap(find.byKey(const Key('add_task_button')));
      await tester.pumpAndSettle();
      expect(find.text('2 pending'), findsOneWidget);

      await tester.tap(find.byType(CheckboxListTile).at(0));
      await tester.pumpAndSettle();
      expect(find.text('1 pending'), findsOneWidget);
      expect(find.text('1 of 2'), findsOneWidget);
      expect(find.textContaining('Gym'), findsWidgets);

      await tester.tap(find.byType(CheckboxListTile).at(1));
      await tester.pumpAndSettle();
      expect(find.text('0 pending'), findsOneWidget);
      expect(find.text('All tasks completed.'), findsOneWidget);
      expect(find.text('Yes'), findsOneWidget);

      await tester.tap(find.text('Log'));
      await tester.pumpAndSettle();
      expect(find.text('Daily Reports'), findsOneWidget);
      expect(find.text('Completed (2)'), findsOneWidget);
      expect(find.text('Pending (0)'), findsOneWidget);
      expect(find.text('Nothing'), findsOneWidget);

      await tester.tap(find.text('Report'));
      await tester.pumpAndSettle();
      expect(find.text('Progress Report'), findsOneWidget);
      expect(find.text('14-Day Summary'), findsOneWidget);
      expect(find.text('Overall completion rate: 100%'), findsOneWidget);
    });

    testWidgets('requires local login and cannot access app after lock', (
      tester,
    ) async {
      final controller = await _createController();
      final auth = AuthController(
        store: FakeAuthStore(),
        biometrics: FakeBiometricService(available: false),
        passwordIterations: 25,
      );
      await auth.initialize();

      await tester.pumpWidget(
        NudgeOutApp(controller: controller, authController: auth),
      );
      await tester.pumpAndSettle();

      expect(find.text('Create local account'), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(2));
      expect(find.byKey(const Key('username_field')), findsOneWidget);
      expect(find.byKey(const Key('password_field')), findsOneWidget);
      expect(find.byKey(const Key('email_field')), findsNothing);
      expect(find.text("Today's Tasks"), findsNothing);

      await tester.tap(find.byKey(const Key('auth_submit_button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('auth_error')), findsOneWidget);
      expect(find.text("Today's Tasks"), findsNothing);

      await tester.enterText(find.byKey(const Key('username_field')), 'owner');
      await tester.enterText(
        find.byKey(const Key('password_field')),
        'secret123',
      );
      await tester.tap(find.byKey(const Key('auth_submit_button')));
      await tester.pumpAndSettle();
      expect(find.text("Today's Tasks"), findsOneWidget);

      await tester.tap(find.byKey(const Key('sign_out_button')));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(2));
      expect(find.text("Today's Tasks"), findsNothing);

      await tester.enterText(find.byKey(const Key('username_field')), 'owner');
      await tester.enterText(
        find.byKey(const Key('password_field')),
        'wrongpass',
      );
      await tester.tap(find.byKey(const Key('auth_submit_button')));
      await tester.pumpAndSettle();
      expect(find.text('Incorrect username or password.'), findsOneWidget);
      expect(find.text("Today's Tasks"), findsNothing);

      await tester.enterText(
        find.byKey(const Key('password_field')),
        'secret123',
      );
      await tester.tap(find.byKey(const Key('auth_submit_button')));
      await tester.pumpAndSettle();
      expect(find.text("Today's Tasks"), findsOneWidget);
    });

    testWidgets('enables fingerprint unlock and unlocks the locked app', (
      tester,
    ) async {
      final controller = await _createController();
      final store = FakeAuthStore();
      final biometrics = FakeBiometricService(available: true, result: true);
      final auth = AuthController(
        store: store,
        biometrics: biometrics,
        passwordIterations: 25,
      );
      await auth.initialize();
      await auth.createAccount(username: 'owner', password: 'secret123');

      await tester.pumpWidget(
        NudgeOutApp(controller: controller, authController: auth),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('biometric_toggle_button')), findsOneWidget);
      await tester.tap(find.byKey(const Key('biometric_toggle_button')));
      await tester.pumpAndSettle();
      expect(auth.biometricEnabled, isTrue);
      expect(store.biometricEnabled, isTrue);

      await tester.tap(find.byKey(const Key('sign_out_button')));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.byKey(const Key('biometric_unlock_button')), findsOneWidget);

      biometrics.result = false;
      await tester.tap(find.byKey(const Key('biometric_unlock_button')));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Fingerprint not recognized. Use your password or try again.',
        ),
        findsOneWidget,
      );
      expect(find.text("Today's Tasks"), findsNothing);

      biometrics.result = true;
      await tester.tap(find.byKey(const Key('biometric_unlock_button')));
      await tester.pumpAndSettle();
      expect(find.text("Today's Tasks"), findsOneWidget);
      expect(auth.status, AuthStatus.signedIn);
    });
  });
}
