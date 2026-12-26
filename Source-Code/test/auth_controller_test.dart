import 'package:flutter_test/flutter_test.dart';
import 'package:nudge_out/models/auth_models.dart';
import 'package:nudge_out/state/auth_controller.dart';

import 'fake_auth_store.dart';
import 'fake_biometric_service.dart';

void main() {
  group('AuthController', () {
    test('first launch requires local account setup', () async {
      final store = FakeAuthStore();
      final auth = AuthController(
        store: store,
        biometrics: FakeBiometricService(available: false),
        passwordIterations: 25,
      );

      await auth.initialize();

      expect(auth.status, AuthStatus.needsSetup);
      expect(auth.username, isNull);
      expect(store.credential, isNull);
    });

    test(
      'creates account with username/password and stores a salted hash',
      () async {
        final store = FakeAuthStore();
        final auth = AuthController(
          store: store,
          biometrics: FakeBiometricService(available: false),
          passwordIterations: 25,
        );
        await auth.initialize();

        final created = await auth.createAccount(
          username: 'Owner_1',
          password: 'secret123',
        );

        expect(created, isTrue);
        expect(auth.status, AuthStatus.signedIn);
        expect(auth.username, 'Owner_1');
        expect(auth.errorMessage, isNull);

        final credential = store.credential!;
        expect(credential.username, 'Owner_1');
        expect(credential.passwordHash, isNot('secret123'));
        expect(credential.passwordHash, isNot(contains('secret123')));
        expect(credential.salt, isNotEmpty);
        expect(credential.iterations, 25);
        expect(
          PasswordHasher.verify(
            password: 'secret123',
            salt: credential.salt,
            expectedHash: credential.passwordHash,
            iterations: credential.iterations,
          ),
          isTrue,
        );
        expect(
          PasswordHasher.verify(
            password: 'wrong-password',
            salt: credential.salt,
            expectedHash: credential.passwordHash,
            iterations: credential.iterations,
          ),
          isFalse,
        );
      },
    );

    test('rejects invalid or missing username/password', () async {
      final auth = AuthController(
        store: FakeAuthStore(),
        biometrics: FakeBiometricService(available: false),
        passwordIterations: 25,
      );
      await auth.initialize();

      expect(
        await auth.createAccount(username: 'ab', password: 'secret123'),
        isFalse,
      );
      expect(auth.status, AuthStatus.needsSetup);
      expect(auth.errorMessage, contains('Username must be 3-32'));

      expect(
        await auth.createAccount(username: 'bad name', password: 'secret123'),
        isFalse,
      );
      expect(auth.errorMessage, contains('Username can use'));

      expect(
        await auth.createAccount(username: 'owner', password: '12345'),
        isFalse,
      );
      expect(auth.errorMessage, contains('at least 6 characters'));
      expect(auth.status, AuthStatus.needsSetup);
    });

    test('requires matching username and password to unlock', () async {
      final store = FakeAuthStore();
      final auth = AuthController(
        store: store,
        biometrics: FakeBiometricService(available: false),
        passwordIterations: 25,
      );
      await auth.initialize();
      await auth.createAccount(username: 'owner', password: 'secret123');
      await auth.signOut();

      expect(auth.status, AuthStatus.signedOut);

      expect(await auth.signIn(username: 'owner', password: 'wrong'), isFalse);
      expect(auth.status, AuthStatus.signedOut);
      expect(auth.errorMessage, 'Incorrect username or password.');

      expect(
        await auth.signIn(username: 'someone-else', password: 'secret123'),
        isFalse,
      );
      expect(auth.status, AuthStatus.signedOut);
      expect(auth.errorMessage, 'Incorrect username or password.');

      expect(
        await auth.signIn(username: 'OWNER', password: 'secret123'),
        isTrue,
      );
      expect(auth.status, AuthStatus.signedIn);
      expect(auth.errorMessage, isNull);
    });

    test('restores account across a cold start', () async {
      final store = FakeAuthStore();
      final first = AuthController(
        store: store,
        biometrics: FakeBiometricService(available: false),
        passwordIterations: 25,
      );
      await first.initialize();
      await first.createAccount(username: 'owner', password: 'secret123');

      final second = AuthController(
        store: store,
        biometrics: FakeBiometricService(available: false),
        passwordIterations: 25,
      );
      await second.initialize();

      expect(second.status, AuthStatus.signedOut);
      expect(second.username, 'owner');
      expect(
        await second.signIn(username: 'owner', password: 'secret123'),
        isTrue,
      );
      expect(second.status, AuthStatus.signedIn);
    });

    test(
      'does not let a signed-in user replace the existing account',
      () async {
        final store = FakeAuthStore();
        final auth = AuthController(
          store: store,
          biometrics: FakeBiometricService(available: false),
          passwordIterations: 25,
        );
        await auth.initialize();
        await auth.createAccount(username: 'owner', password: 'secret123');

        final originalHash = store.credential!.passwordHash;
        final replaced = await auth.createAccount(
          username: 'intruder',
          password: 'otherpass',
        );

        expect(replaced, isFalse);
        expect(auth.errorMessage, contains('already exists'));
        expect(store.credential!.username, 'owner');
        expect(store.credential!.passwordHash, originalHash);
      },
    );

    test('enables fingerprint unlock and restores it on cold start', () async {
      final store = FakeAuthStore();
      final biometrics = FakeBiometricService(available: true, result: true);
      final auth = AuthController(
        store: store,
        biometrics: biometrics,
        passwordIterations: 25,
      );
      await auth.initialize();
      await auth.createAccount(username: 'owner', password: 'secret123');

      expect(auth.biometricsAvailable, isTrue);
      expect(auth.biometricEnabled, isFalse);

      expect(await auth.enableBiometricUnlock(), isTrue);
      expect(auth.biometricEnabled, isTrue);
      expect(store.biometricEnabled, isTrue);
      expect(biometrics.authenticateCalls, 1);

      await auth.signOut();
      expect(auth.status, AuthStatus.signedOut);

      final second = AuthController(
        store: store,
        biometrics: biometrics,
        passwordIterations: 25,
      );
      await second.initialize();

      expect(second.status, AuthStatus.signedOut);
      expect(second.biometricEnabled, isTrue);
      expect(await second.unlockWithBiometrics(), isTrue);
      expect(second.status, AuthStatus.signedIn);
      expect(second.errorMessage, isNull);
    });

    test('failed or cancelled fingerprint keeps the app locked', () async {
      final store = FakeAuthStore();
      final biometrics = FakeBiometricService(available: true, result: true);
      final auth = AuthController(
        store: store,
        biometrics: biometrics,
        passwordIterations: 25,
      );
      await auth.initialize();
      await auth.createAccount(username: 'owner', password: 'secret123');
      await auth.enableBiometricUnlock();
      await auth.signOut();

      biometrics.result = false;
      expect(await auth.unlockWithBiometrics(), isFalse);
      expect(auth.status, AuthStatus.signedOut);
      expect(auth.errorMessage, contains('Fingerprint not recognized'));
      expect(
        await auth.signIn(username: 'owner', password: 'secret123'),
        isTrue,
      );
    });

    test(
      'rejects fingerprint unlock when unavailable or not enabled',
      () async {
        final unavailable = AuthController(
          store: FakeAuthStore(),
          biometrics: FakeBiometricService(available: false),
          passwordIterations: 25,
        );
        await unavailable.initialize();
        await unavailable.createAccount(
          username: 'owner',
          password: 'secret123',
        );
        expect(unavailable.biometricsAvailable, isFalse);
        expect(await unavailable.enableBiometricUnlock(), isFalse);
        expect(unavailable.errorMessage, contains('not available'));

        final disabled = AuthController(
          store: FakeAuthStore(),
          biometrics: FakeBiometricService(available: true),
          passwordIterations: 25,
        );
        await disabled.initialize();
        await disabled.createAccount(username: 'owner', password: 'secret123');
        await disabled.signOut();
        expect(await disabled.unlockWithBiometrics(), isFalse);
        expect(disabled.status, AuthStatus.signedOut);
        expect(disabled.errorMessage, contains('not enabled'));
      },
    );

    test('can disable fingerprint unlock', () async {
      final store = FakeAuthStore();
      final biometrics = FakeBiometricService(available: true, result: true);
      final auth = AuthController(
        store: store,
        biometrics: biometrics,
        passwordIterations: 25,
      );
      await auth.initialize();
      await auth.createAccount(username: 'owner', password: 'secret123');
      await auth.enableBiometricUnlock();

      await auth.disableBiometricUnlock();

      expect(auth.biometricEnabled, isFalse);
      expect(store.biometricEnabled, isFalse);
      await auth.signOut();
      expect(await auth.unlockWithBiometrics(), isFalse);
      expect(auth.status, AuthStatus.signedOut);
    });
  });
}
