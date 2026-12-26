import 'package:flutter_test/flutter_test.dart';
import 'package:nudge_out/models/auth_models.dart';
import 'package:nudge_out/state/auth_controller.dart';

import 'fake_auth_store.dart';

void main() {
  group('AuthController', () {
    test('first launch requires local account setup', () async {
      final store = FakeAuthStore();
      final auth = AuthController(store: store, passwordIterations: 25);

      await auth.initialize();

      expect(auth.status, AuthStatus.needsSetup);
      expect(auth.username, isNull);
      expect(store.credential, isNull);
    });

    test(
      'creates account with username/password and stores a salted hash',
      () async {
        final store = FakeAuthStore();
        final auth = AuthController(store: store, passwordIterations: 25);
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
      final auth = AuthController(store: store, passwordIterations: 25);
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
      final first = AuthController(store: store, passwordIterations: 25);
      await first.initialize();
      await first.createAccount(username: 'owner', password: 'secret123');

      final second = AuthController(store: store, passwordIterations: 25);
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
        final auth = AuthController(store: store, passwordIterations: 25);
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
  });
}
