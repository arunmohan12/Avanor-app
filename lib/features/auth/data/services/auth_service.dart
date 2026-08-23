abstract interface class AuthService {
  Future<void> signIn({required String email, required String password});
}
