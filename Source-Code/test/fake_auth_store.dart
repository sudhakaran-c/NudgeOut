import 'package:nudge_out/data/auth_store.dart';
import 'package:nudge_out/models/auth_models.dart';

class FakeAuthStore implements AuthStore {
  StoredCredential? credential;

  @override
  Future<StoredCredential?> readCredential() async => credential;

  @override
  Future<void> writeCredential(StoredCredential credential) async {
    this.credential = credential;
  }
}
