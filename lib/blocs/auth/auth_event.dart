import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();
}

class SignupRequested extends AuthEvent {
  final Map<String, dynamic> body;
  const SignupRequested(this.body);
  @override List<Object?> get props => [body];
}

class LoginRequested extends AuthEvent {
  final String email;
  final String password;
  const LoginRequested(this.email, this.password);
  @override List<Object?> get props => [email, password];
}

class LoginSuccessEvent extends AuthEvent {
  final Map<String, dynamic> data;

  const LoginSuccessEvent(this.data);

  @override
  List<Object?> get props => [data];
}