import '../models/auth_session.dart';
import '../services/auth_service.dart';
import '../../../../core/storage/secure_storage.dart';

final class AuthRepository {
  AuthRepository(this._authService, this._secureStorage);
  final AuthService _authService;
  final SecureStorage _secureStorage;

  Future<AuthSession> signIn({
    required String email,
    required String password,
  }) async {
    final session = await _authService.signIn(email: email, password: password);

    await _secureStorage.saveAccessToken(session.accessToken);

    return session;
  }
}
