import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/auth_models.dart';

abstract class AuthStore {
  Future<StoredCredential?> readCredential();

  Future<void> writeCredential(StoredCredential credential);

  Future<bool> readBiometricEnabled();

  Future<void> writeBiometricEnabled(bool enabled);
}

class SharedPreferencesAuthStore implements AuthStore {
  static const String storageKey = 'nudgeout.auth.v1';
  static const String biometricKey = 'nudgeout.auth.biometric_enabled';

  @override
  Future<StoredCredential?> readCredential() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(storageKey);
      if (raw == null || raw.isEmpty) {
        return null;
      }
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return null;
      }
      return StoredCredential.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> writeCredential(StoredCredential credential) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, jsonEncode(credential.toJson()));
  }

  @override
  Future<bool> readBiometricEnabled() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(biometricKey) ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> writeBiometricEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(biometricKey, enabled);
  }
}
