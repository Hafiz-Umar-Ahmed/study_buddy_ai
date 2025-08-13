part of 'auth_bloc.dart';

@immutable
sealed class AuthEvent {}

final class AuthStarted extends AuthEvent {}

final class AuthEmailSignUpRequested extends AuthEvent {
  final String email;
  final String password;
  final String name;

  AuthEmailSignUpRequested({
    required this.name,
    required this.email,
    required this.password,
  });
}

final class AuthGoogleSignUpRequested extends AuthEvent {}

final class AuthSignInRequested extends AuthEvent {
  final String email;
  final String password;

  AuthSignInRequested({required this.email, required this.password});
}

final class AuthSignOutRequested extends AuthEvent {}
