import 'package:flutter_test/flutter_test.dart';
import 'package:nudge_out/main.dart';
import 'package:nudge_out/models/nudge_models.dart';
import 'package:nudge_out/state/auth_controller.dart';
import 'package:nudge_out/state/nudge_controller.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_auth_store.dart';
import 'fake_biometric_service.dart';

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
      final auth = await _createSignedInAuth();

      await tester.pumpWidget(
        NudgeOutApp(controller: controller, authController: auth),
      );
      await tester.pumpAndSettle();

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

    testWidgets(
      'requires local username/password login and cannot access app after lock',
      (tester) async {
        final controller = NudgeController(
          now: DateTime(2026, 12, 26),
          seedSampleData: true,
        );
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

        // First launch: account creation with only username and password fields.
        expect(find.text('Create local account'), findsOneWidget);
        expect(find.byType(TextField), findsNWidgets(2));
        expect(find.byKey(const Key('username_field')), findsOneWidget);
        expect(find.byKey(const Key('password_field')), findsOneWidget);
        expect(find.byKey(const Key('email_field')), findsNothing);
        expect(find.text('One Action Today'), findsNothing);

        // Empty submit is rejected and stays locked.
        await tester.tap(find.byKey(const Key('auth_submit_button')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('auth_error')), findsOneWidget);
        expect(find.text('One Action Today'), findsNothing);

        // Create the local account and reach the app.
        await tester.enterText(
          find.byKey(const Key('username_field')),
          'owner',
        );
        await tester.enterText(
          find.byKey(const Key('password_field')),
          'secret123',
        );
        await tester.tap(find.byKey(const Key('auth_submit_button')));
        await tester.pumpAndSettle();
        expect(find.text('One Action Today'), findsOneWidget);

        // Lock the app again; the app content is hidden behind login.
        await tester.tap(find.byKey(const Key('sign_out_button')));
        await tester.pumpAndSettle();
        expect(find.text('Welcome back'), findsOneWidget);
        expect(find.byType(TextField), findsNWidgets(2));
        expect(find.text('One Action Today'), findsNothing);

        // Wrong password is rejected.
        await tester.enterText(
          find.byKey(const Key('username_field')),
          'owner',
        );
        await tester.enterText(
          find.byKey(const Key('password_field')),
          'wrongpass',
        );
        await tester.tap(find.byKey(const Key('auth_submit_button')));
        await tester.pumpAndSettle();
        expect(find.text('Incorrect username or password.'), findsOneWidget);
        expect(find.text('One Action Today'), findsNothing);

        // Correct credentials unlock the app.
        await tester.enterText(
          find.byKey(const Key('password_field')),
          'secret123',
        );
        await tester.tap(find.byKey(const Key('auth_submit_button')));
        await tester.pumpAndSettle();
        expect(find.text('One Action Today'), findsOneWidget);
      },
    );

    testWidgets('enables fingerprint unlock and unlocks the locked app', (
      tester,
    ) async {
      final controller = NudgeController(
        now: DateTime(2026, 12, 26),
        seedSampleData: true,
      );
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
      expect(find.text('One Action Today'), findsNothing);

      biometrics.result = true;
      await tester.tap(find.byKey(const Key('biometric_unlock_button')));
      await tester.pumpAndSettle();
      expect(find.text('One Action Today'), findsOneWidget);
      expect(auth.status, AuthStatus.signedIn);
    });
  });
}
