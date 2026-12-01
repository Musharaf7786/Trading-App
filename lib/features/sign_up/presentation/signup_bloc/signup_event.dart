part of 'signup_bloc.dart';

@immutable
sealed class SignupEvent {}
class SignupSubmitted extends SignupEvent {
  final String email;
  final String password;
  final String confirmPassword;

  SignupSubmitted({
    required this.email,
    required this.password,
    required this.confirmPassword,
  });
}