import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(AuthLoading()) {
    on<AuthStarted>((event, emit) {
      emit(Unauthenticated());
    });
    on<AuthSubmitted>((event, emit) async {
      emit(AuthLoading());
      await Future.delayed(const Duration(milliseconds: 400));
      if (event.email == 'demo@azodha.com' && event.password == 'pass123') {
        emit(Authenticated(event.email));
      } else {
        emit(Unauthenticated(error: 'Invalid credentials'));
      }
    });
    on<AuthLoggedOut>((event, emit) {
      emit(Unauthenticated());
    });
  }
}
