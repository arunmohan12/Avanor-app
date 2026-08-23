import '../services/auth_service.dart';

final class AuthRepository {
  AuthRepository(this._authService);

  final AuthService _authService;

  Future<void> signIn({required String email, required String password}) {
    return _authService.signIn(email: email, password: password);
  }
}
