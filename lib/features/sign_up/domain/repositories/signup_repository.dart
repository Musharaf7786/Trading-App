abstract class SignupRepository {
  Future<void> register({
    required String email,
    required String password,
  });
}