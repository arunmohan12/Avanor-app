import '../models/auth_session.dart';

abstract interface class AuthService {
  Future<AuthSession> signIn({required String email, required String password});
}
