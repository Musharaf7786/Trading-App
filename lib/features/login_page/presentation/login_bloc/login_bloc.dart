import 'package:bloc/bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:meta/meta.dart';

import '../../domain/repositories/login_repository.dart';

part 'login_event.dart';
part 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {

  final LoginRepository loginRepository;

  LoginBloc({
    required this.loginRepository,
  }) : super(LoginInitial()) {

    on<LoginSubmitted>(_onLoginSubmitted);

  }

  Future<void> _onLoginSubmitted(
      LoginSubmitted event,
      Emitter<LoginState> emit,
      ) async {

    emit(LoginLoading());

    try {

      await loginRepository.login(
        email: event.email,
        password: event.password,
      );

      emit(LoginSuccess());

    } on FirebaseAuthException catch (e) {

      String errorMessage;

      switch (e.code) {

        case 'user-not-found':
          errorMessage = 'No account found with this email address.';
          break;

        case 'wrong-password':
          errorMessage = 'Incorrect password. Please try again.';
          break;

        case 'invalid-credential':
          errorMessage = 'Invalid email or password.';
          break;

        case 'invalid-email':
          errorMessage = 'Please enter a valid email address.';
          break;

        case 'user-disabled':
          errorMessage = 'This account has been disabled.';
          break;

        case 'too-many-requests':
          errorMessage = 'Too many attempts. Please try again later.';
          break;

        case 'network-request-failed':
          errorMessage = 'Network error. Please check your internet connection.';
          break;

        default:
          errorMessage = e.message ?? 'Login failed. Please try again.';

      }

      emit(LoginFailure(errorMessage));

    } catch (e) {

      emit(LoginFailure(
        'Something went wrong. Please try again.',
      ));

    }

  }

}