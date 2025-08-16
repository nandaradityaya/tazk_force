part of 'auth_bloc.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object> get props => [];
}

final class AuthInitial extends AuthState {}

final class AuthLoading extends AuthState {}

final class AuthFailed extends AuthState {
  final String e;
  const AuthFailed(this.e);

  @override
  List<Object> get props => [e];
}

class AuthSuccess extends AuthState {
  final UserModel user;
  const AuthSuccess(this.user);
  @override
  List<Object> get props => [user];
}

class AuthChangePasswordLoading extends AuthState {}

class AuthChangePasswordSuccess extends AuthState {}

class AuthChangePasswordFailed extends AuthState {
  final String e;

  const AuthChangePasswordFailed(this.e);

  @override
  List<Object> get props => [e];
}

class AuthChangePasswordRequired extends AuthState {}
