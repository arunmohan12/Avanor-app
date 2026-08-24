import '../models/auth_session.dart';
import '../services/auth_service.dart';
import '../../../../core/storage/secure_storage.dart';
import '../models/auth_user.dart';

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

  Future<AuthUser?> restoreSession() async {
    final token = await _secureStorage.readAccessToken();

    if (token == null || token.isEmpty) {
      return null;
    }

    try {
      return await _authService.getCurrentUser(token: token);
    } catch (_) {
      await _secureStorage.deleteAccessToken();

      return null;
    }
  }

  Future<void> logout() async {
    final token = await _secureStorage.readAccessToken();

    if (token != null && token.isNotEmpty) {
      try {
        await _authService.logout(token: token);
      } finally {
        await _secureStorage.deleteAccessToken();
      }

      return;
    }

    await _secureStorage.deleteAccessToken();
  }

  Future<bool> hasStoredSession() async {
    final token = await _secureStorage.readAccessToken();

    return token != null && token.isNotEmpty;
  }
}
