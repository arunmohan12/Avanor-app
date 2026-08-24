import '../models/auth_session.dart';
import '../models/auth_user.dart';

abstract interface class AuthService {
  Future<AuthSession> signIn({required String email, required String password});

  Future<AuthUser> getCurrentUser({required String token});

  Future<void> logout({required String token});
}
