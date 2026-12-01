import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleSignInServices {
    static final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

    static final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

    static bool isInitialize = false;

    // Initialize Google Sign-In
    static Future<void> initSignIn() async {
        if (!isInitialize) {
            await _googleSignIn.initialize(
                    serverClientId:
            "480371033532-kkcn97paeof2lji3jbc0nmjdqeocjace.apps.googleusercontent.com",
      );

            isInitialize = true;
        }
    }

    // Sign in using Google
    static Future<UserCredential?>

    signInWithGoogle() async {
        try {
            // Initialize Google Sign-In before authentication
            await initSignIn ();

            // Open Google account selection
            final GoogleSignInAccount googleUser =
                    await _googleSignIn.authenticate();

            // Get Google authentication token
            final idToken =googleUser.authentication.idToken;

            if (idToken == null) {
                throw FirebaseAuthException(
                        code:'missing-google-id-token',
                        message:'Google ID token is null.',
        );
            }

            // Create Firebase credential
            final credential =GoogleAuthProvider.credential(
                    idToken:idToken,
      );

            // Authenticate with Firebase
            final UserCredential userCredential =
                    await _firebaseAuth.signInWithCredential(credential);

            final User?user = userCredential.user;

            if (user != null) {
                final userDoc =FirebaseFirestore.instance
                        .collection('users')
                        .doc(user.uid);

                final docSnapshot =await userDoc.get();

                if (!docSnapshot.exists) {
                    await userDoc.set({
                            'uid':user.uid,
                            'email':user.email ? ? '',
                            'name':user.displayName ? ? user.email ?.split('@')[0] ? ? '',
                            'timeStamp':FieldValue.serverTimestamp(),
          });
                }
            }

            return userCredential;
        } catch (e) {
            print('Google Sign-In Error: $e');
            rethrow;
        }
    }

    // Sign out
    static Future<void> signOut() async {
        try {
            await _googleSignIn.signOut();
            await _firebaseAuth.signOut();
        } catch (e) {
            print('Google Sign-Out Error: $e');
            rethrow;
        }
    }

    // Get currently logged-in user
    static User?

    getCurrentUser() {
        return _firebaseAuth.currentUser;
    }
}