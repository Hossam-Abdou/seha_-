part of 'auth_cubit.dart';

abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthSuccess extends AuthState {
  final String userId;
  final String role;
  
  AuthSuccess({required this.userId, required this.role});
}

class AuthError extends AuthState {
  final String message;

  AuthError(this.message);
}
