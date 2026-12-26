import 'package:nudge_out/data/auth_store.dart';
import 'package:nudge_out/models/auth_models.dart';

class FakeAuthStore implements AuthStore {
  StoredCredential? credential;
  bool biometricEnabled = false;

  @override
  Future<StoredCredential?> readCredential() async => credential;

  @override
  Future<void> writeCredential(StoredCredential credential) async {
    this.credential = credential;
  }

  @override
  Future<bool> readBiometricEnabled() async => biometricEnabled;

  @override
  Future<void> writeBiometricEnabled(bool enabled) async {
    biometricEnabled = enabled;
  }
}
