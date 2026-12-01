import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/repositories/login_repository.dart';

class LoginRepositoryImpl implements LoginRepository {
  final FirebaseAuth firebaseAuth;

  LoginRepositoryImpl({
    required this.firebaseAuth,
  });

  @override
  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    return await firebaseAuth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }
}