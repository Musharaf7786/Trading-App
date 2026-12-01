import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

import '../../domain/repositories/splash_repository.dart';

part 'splash_event.dart';

part 'splash_state.dart';

class SplashBloc extends Bloc<SplashEvent, SplashState> {
  final SplashRepository splashRepository;

  SplashBloc({required this.splashRepository}) : super(SplashInitial()) {
    on<SplashStarted>(_onSplashStarted);
  }

  Future<void> _onSplashStarted(
    SplashStarted event,
    Emitter<SplashState> emit,
  ) async {
    await Future.delayed(const Duration(seconds: 3));

    final bool isLoggedIn = await splashRepository.isUserLoggedIn();

    if (isLoggedIn) {
      emit(SplashNavigateToHome());
    } else {
      emit(SplashNavigateToAuth());
    }
  }
}
