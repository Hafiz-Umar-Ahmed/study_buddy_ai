import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:study_buddy_ai/data/repository/auth_repository.dart';
import 'package:study_buddy_ai/models/result.dart';
import 'package:study_buddy_ai/models/user.dart' as model;

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;

  AuthBloc(this._authRepository) : super(AuthInitial()) {
    on<AuthStarted>(_onAuthStarted);
    on<AuthEmailSignUpRequested>(_onAuthEmailSignUpRequested);
    on<AuthGoogleSignUpRequested>(_onAuthGoogleSignUpRequested);
    on<AuthSignInRequested>(_onAuthSignInRequested);
    on<AuthSignOutRequested>(_onAuthSignOutRequested);
  }
  void _onAuthStarted(AuthStarted event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final firebaseuser = await _authRepository.getUser();
      if (firebaseuser != null) {
        final userData = await _authRepository.getUserData(firebaseuser.uid);
        if (userData != null) {
          emit(AuthSuccess(user: userData));
          return;
        }
      }
    } on Exception catch (e) {
      debugPrint(e.toString());
    }
    return emit(AuthInitial());
  }

  void _onAuthSignOutRequested(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    if ((await _authRepository.signOut())) {
      emit(AuthInitial());
    } else {
      emit(AuthInitial());
      debugPrint('there is somthing wrong in signing out');
    }
  }

  void _onAuthSignInRequested(
    AuthSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final String email = event.email;
    final String password = event.password;
    if (password.length < 6) {
      return emit(
        AuthFailure(
          errorMessage: 'Password cannot be smaller than 6 characters',
        ),
      );
    }
    if (!(email.contains('@'))) {
      return emit(AuthFailure(errorMessage: 'Invalid Email'));
    }
    try {
      final Result result = await _authRepository.signInWithEmail(
        email,
        password,
      );
      if (result.isSuccess) {
        return emit(AuthSuccess(user: result.data!));
      }
    } catch (e) {
      return emit(AuthFailure(errorMessage: e.toString()));
    }
    return emit(AuthFailure(errorMessage: 'Email sign-in Failed'));
  }

  void _onAuthGoogleSignUpRequested(
    AuthGoogleSignUpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final Result result = await _authRepository.signInWithGoogle();
      if (result.isSuccess) {
        return emit(AuthSuccess(user: result.data!));
      }
    } catch (e) {
      return emit(AuthFailure(errorMessage: e.toString()));
    }
    return emit(AuthFailure(errorMessage: "Google sign-up failed"));
  }

  void _onAuthEmailSignUpRequested(
    AuthEmailSignUpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    final email = event.email;
    final password = event.password;
    final name = event.name;
    if (password.length < 6) {
      return emit(
        AuthFailure(
          errorMessage: 'Password cannot be smaller than 6 characters',
        ),
      );
    }
    if (!(email.contains('@'))) {
      return emit(AuthFailure(errorMessage: 'Not a valid Email'));
    }
    try {
      final Result user = await _authRepository.signUpWithEmail(
        email,
        password,
        name,
      );
      if (user.isSuccess) {
        return emit(AuthSuccess(user: user.data!));
      }
    } catch (e) {
      return emit(AuthFailure(errorMessage: e.toString()));
    }
    return emit(AuthFailure(errorMessage: 'Email Sign-up failed '));
  }
}
