part of 'splash_bloc.dart';

@immutable
sealed class SplashState {}

class SplashInitial extends SplashState {}

class SplashNavigateToAuth extends SplashState {}

class SplashNavigateToHome extends SplashState {}