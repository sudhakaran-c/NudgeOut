import 'package:flutter/foundation.dart';

import '../data/auth_store.dart';
import '../models/auth_models.dart';

enum AuthStatus { loading, needsSetup, signedOut, signedIn }

class AuthController extends ChangeNotifier {
  AuthController({
    AuthStore? store,
    this.passwordIterations = kDefaultPasswordIterations,
  }) : _store = store ?? SharedPreferencesAuthStore();

  final AuthStore _store;
  final int passwordIterations;

  AuthStatus _status = AuthStatus.loading;
  StoredCredential? _credential;
  String? _errorMessage;
  bool _busy = false;

  AuthStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isBusy => _busy;
  String? get username => _credential?.username;

  Future<void> initialize() async {
    _errorMessage = null;
    final credential = await _store.readCredential();
    _credential = credential;
    _status = credential == null ? AuthStatus.needsSetup : AuthStatus.signedOut;
    notifyListeners();
  }

  Future<bool> createAccount({
    required String username,
    required String password,
  }) async {
    if (_busy) {
      return false;
    }
    _busy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final trimmedUsername = username.trim();
      final usernameError = validateUsername(trimmedUsername);
      if (usernameError != null) {
        _errorMessage = usernameError;
        return false;
      }
      final passwordError = validatePassword(password);
      if (passwordError != null) {
        _errorMessage = passwordError;
        return false;
      }
      if (_credential != null) {
        _errorMessage = 'An account already exists on this device.';
        return false;
      }

      final salt = PasswordHasher.generateSalt();
      final hash = PasswordHasher.deriveHash(
        password: password,
        salt: salt,
        iterations: passwordIterations,
      );
      final credential = StoredCredential(
        username: trimmedUsername,
        salt: salt,
        passwordHash: hash,
        iterations: passwordIterations,
      );
      await _store.writeCredential(credential);
      _credential = credential;
      _status = AuthStatus.signedIn;
      return true;
    } catch (_) {
      _errorMessage = 'Could not create the local account. Please try again.';
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<bool> signIn({
    required String username,
    required String password,
  }) async {
    if (_busy) {
      return false;
    }
    _busy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final trimmedUsername = username.trim();
      if (trimmedUsername.isEmpty || password.isEmpty) {
        _errorMessage = 'Enter your username and password.';
        return false;
      }

      final credential = _credential ?? await _store.readCredential();
      if (credential == null) {
        _credential = null;
        _status = AuthStatus.needsSetup;
        _errorMessage = 'No local account exists yet. Create one first.';
        return false;
      }
      _credential = credential;

      final usernameMatches =
          credential.username.toLowerCase() == trimmedUsername.toLowerCase();
      final passwordMatches = PasswordHasher.verify(
        password: password,
        salt: credential.salt,
        expectedHash: credential.passwordHash,
        iterations: credential.iterations,
      );
      if (!usernameMatches || !passwordMatches) {
        _errorMessage = 'Incorrect username or password.';
        return false;
      }

      _status = AuthStatus.signedIn;
      return true;
    } catch (_) {
      _errorMessage = 'Could not verify the account. Please try again.';
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    _status = AuthStatus.signedOut;
    _errorMessage = null;
    notifyListeners();
  }

  static String? validateUsername(String username) {
    final value = username.trim();
    if (value.length < 3 || value.length > 32) {
      return 'Username must be 3-32 characters (letters, numbers, ., _, -).';
    }
    if (!RegExp(r'^[A-Za-z0-9._-]+$').hasMatch(value)) {
      return 'Username can use letters, numbers, ., _, and - only.';
    }
    return null;
  }

  static String? validatePassword(String password) {
    if (password.length < 6) {
      return 'Password must be at least 6 characters.';
    }
    if (password.length > 128) {
      return 'Password must be 128 characters or fewer.';
    }
    return null;
  }
}
