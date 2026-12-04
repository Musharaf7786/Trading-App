import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../../domain/repositories/signup_repository.dart';

class SignupRepositoryImpl implements SignupRepository {
  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firebaseFirestore;

  SignupRepositoryImpl({required this.firebaseAuth, required this.firebaseFirestore});

  @override
  Future<void> register({required String email, required String password}) async {
    debugPrint('1 creating user');
    // Create user account in Firebase Authentication.
    final UserCredential userCredential = await firebaseAuth.createUserWithEmailAndPassword(email: email.trim(), password: password);
    debugPrint('2 user created ${userCredential.user?.uid}');

    final User user = userCredential.user!;

    // if (user == null) {
    //   throw Exception('User account could not be created.');
    // }

    // Generate the user's name from the email address.
    // final String name = user.email!.split('@')[0];

    // Save user details in Cloud Firestore.
    await firebaseFirestore.collection('users').doc(user.uid).set({
      'uid': user.uid,
      'email': user.email,
      'name': user.email!.split('@')[0],
    }).timeout(const Duration(seconds: 10));
    debugPrint('3 firestore saved');
  }
}
