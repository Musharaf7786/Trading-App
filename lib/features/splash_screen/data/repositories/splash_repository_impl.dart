import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/repositories/splash_repository.dart';

class SplashRepositoryImpl implements SplashRepository {
  final FirebaseAuth firebaseAuth;

  SplashRepositoryImpl({required this.firebaseAuth});

  @override
  Future<bool> isUserLoggedIn() async {
    return firebaseAuth.currentUser != null;
  }
}
