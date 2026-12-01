import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/repositories/signup_repository.dart';

class SignupRepositoryImpl implements SignupRepository {
  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firebaseFirestore;

  SignupRepositoryImpl({
    required this.firebaseAuth,
    required this.firebaseFirestore,
  });

  @override
  Future<void> register({
    required String email,
    required String password,
  }) async {
    // Create user account in Firebase Authentication.
    final UserCredential userCredential =
    await firebaseAuth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final User? user = userCredential.user;

    if (user == null) {
      throw Exception('User account could not be created.');
    }

    // Generate the user's name from the email address.
    final String name = user.email!.split('@')[0];

    // Save user details in Cloud Firestore.
    await firebaseFirestore
        .collection('users')
        .doc(user.uid)
        .set({
      'uid': user.uid,
      'email': user.email,
      'name': name,
    });
  }
}