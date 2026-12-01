import 'package:bloc/bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:meta/meta.dart';

import '../../domain/repositories/signup_repository.dart';

part 'signup_event.dart';
part 'signup_state.dart';

class SignupBloc extends Bloc<SignupEvent, SignupState> {
  final SignupRepository signupRepository;

  SignupBloc({
    required this.signupRepository,
  }) : super(SignupInitial()) {
    on<SignupSubmitted>(_onSignupSubmitted);
  }

  Future<void> _onSignupSubmitted(
      SignupSubmitted event,
      Emitter<SignupState> emit,
      ) async {
    // Validate mandatory fields.
    if (event.email.trim().isEmpty || event.password.isEmpty) {
      emit(SignupFailure('Please fill the mandatory fields'));
      return;
    }

    // Validate email.
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(event.email.trim())) {
      emit(SignupFailure('Please enter a valid email address'));
      return;
    }

    // Validate password.
    if (event.password.length < 6) {
      emit(SignupFailure('Password must contain at least 6 characters'));
      return;
    }

    // Validate confirm password.
    if (event.confirmPassword.isEmpty) {
      emit(SignupFailure('Please confirm your password'));
      return;
    }

    if (event.confirmPassword != event.password) {
      emit(SignupFailure('Confirm password is incorrect'));
      return;
    }

    emit(SignupLoading());

    try {
      await signupRepository.register(
        email: event.email,
        password: event.password,
      );

      emit(SignupSuccess());
    } on FirebaseAuthException catch (e) {
      emit(SignupFailure(_getFirebaseAuthError(e)));
    } catch (e) {
      emit(SignupFailure(_getGeneralError(e)));
    }
  }

  String _getFirebaseAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'An account already exists with this email address.';

      case 'invalid-email':
        return 'Please enter a valid email address.';

      case 'weak-password':
        return 'Your password is too weak. Please use a stronger password.';

      case 'operation-not-allowed':
        return 'Email and password signup is currently disabled.';

      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';

      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';

      default:
        return e.message ?? 'Account creation failed. Please try again.';
    }
  }

  String _getGeneralError(Object e) {
    return 'Account creation failed. Please try again.';
  }
}
