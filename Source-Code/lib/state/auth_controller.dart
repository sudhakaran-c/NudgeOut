import 'package:flutter/foundation.dart';

import '../data/auth_store.dart';
import '../data/biometric_service.dart';
import '../models/auth_models.dart';

enum AuthStatus { loading, needsSetup, signedOut, signedIn }

class AuthController extends ChangeNotifier {
  AuthController({
    AuthStore? store,
    BiometricService? biometrics,
    this.passwordIterations = kDefaultPasswordIterations,
  }) : _store = store ?? SharedPreferencesAuthStore(),
       _biometrics = biometrics ?? LocalAuthBiometricService();

  final AuthStore _store;
  final BiometricService _biometrics;
  final int passwordIterations;

  AuthStatus _status = AuthStatus.loading;
  StoredCredential? _credential;
  String? _errorMessage;
  bool _busy = false;
  bool _biometricAvailable = false;
  bool _biometricEnabled = false;

  AuthStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isBusy => _busy;
  String? get username => _credential?.username;
  bool get biometricsAvailable => _biometricAvailable && _credential != null;
  bool get biometricEnabled => _biometricEnabled && biometricsAvailable;

  Future<void> initialize() async {
    _errorMessage = null;
    final credential = await _store.readCredential();
    _credential = credential;
    _status = credential == null ? AuthStatus.needsSetup : AuthStatus.signedOut;
    _biometricAvailable = await _biometrics.isAvailable();
    _biometricEnabled =
        credential != null && await _store.readBiometricEnabled();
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

  Future<bool> enableBiometricUnlock() async {
    if (_busy) {
      return false;
    }
    if (_credential == null) {
      _errorMessage = 'Create or sign in to an account first.';
      notifyListeners();
      return false;
    }
    if (!_biometricAvailable) {
      _errorMessage = 'Fingerprint is not available on this device.';
      notifyListeners();
      return false;
    }

    _busy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final verified = await _biometrics.authenticate(
        reason: 'Confirm fingerprint to enable NudgeOut unlock',
      );
      if (!verified) {
        _errorMessage = 'Fingerprint verification failed or was cancelled.';
        return false;
      }
      await _store.writeBiometricEnabled(true);
      _biometricEnabled = true;
      return true;
    } catch (_) {
      _errorMessage = 'Could not enable fingerprint unlock.';
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> disableBiometricUnlock() async {
    if (!_biometricEnabled) {
      return;
    }
    try {
      await _store.writeBiometricEnabled(false);
    } catch (_) {
      // Keep the in-memory state consistent even if storage fails.
    }
    _biometricEnabled = false;
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> unlockWithBiometrics() async {
    if (_busy) {
      return false;
    }
    if (_credential == null || !_biometricAvailable || !_biometricEnabled) {
      _errorMessage = 'Fingerprint unlock is not enabled for this account.';
      notifyListeners();
      return false;
    }

    _busy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final verified = await _biometrics.authenticate(
        reason: 'Unlock NudgeOut',
      );
      if (!verified) {
        _errorMessage =
            'Fingerprint not recognized. Use your password or try again.';
        return false;
      }
      _status = AuthStatus.signedIn;
      return true;
    } catch (_) {
      _errorMessage = 'Fingerprint verification failed. Use your password.';
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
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
