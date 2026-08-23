import 'auth_service.dart';

final class FakeAuthService implements AuthService {
  @override
  Future<void> signIn({required String email, required String password}) async {
    await Future<void>.delayed(const Duration(seconds: 1));
  }
}
