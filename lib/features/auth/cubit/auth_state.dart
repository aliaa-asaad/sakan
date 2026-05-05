part of 'auth_cubit.dart';

abstract class AuthState extends Equatable {
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthSuccess extends AuthState {
  final String role;
   AuthSuccess({required this.role});
  bool get isAdmin => role == AppConfig.adminRole;
  @override
  List<Object?> get props => [role];
}

class AuthError extends AuthState {
  final String message;
   AuthError({required this.message});
  @override
  List<Object?> get props => [message];
}
