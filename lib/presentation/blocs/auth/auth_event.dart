import 'package:equatable/equatable.dart';
import '../../../../domain/entities/user.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AppStarted extends AuthEvent {}

class LoggedIn extends AuthEvent {
  final User user;

  const LoggedIn({required this.user});

  @override
  List<Object?> get props => [user];
}

class LoggedOut extends AuthEvent {}

class LoginSubmitted extends AuthEvent {
  final String email;
  final String password;

  const LoginSubmitted({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class RegisterSubmitted extends AuthEvent {
  final User user;

  const RegisterSubmitted({required this.user});

  @override
  List<Object?> get props => [user];
}

class UpdateProfileSubmitted extends AuthEvent {
  final User user;

  const UpdateProfileSubmitted({required this.user});

  @override
  List<Object?> get props => [user];
}
