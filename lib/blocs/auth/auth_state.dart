import 'package:equatable/equatable.dart';

abstract class AuthState extends Equatable {
  const AuthState();
  @override List<Object?> get props => [];
}

class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}
// class AuthSuccess extends AuthState {
//   final Map<String, dynamic> data;
//   const AuthSuccess(this.data);
//   @override List<Object?> get props => [data];
// }

// class AuthSuccess extends AuthState {
//   final Map<String, dynamic> data;
//   const AuthSuccess(this.data);
//
//   Map<String, dynamic> get user => data["user"];
// }

class AuthSuccess extends AuthState {
  final Map<String, dynamic> data;
  final bool isSignup;

  const AuthSuccess(this.data, {this.isSignup = false});

  Map<String, dynamic> get user => data["user"];

  @override
  List<Object?> get props => [data, isSignup];
}

class AuthFailure extends AuthState {
  final String message;
  const AuthFailure(this.message);
  @override List<Object?> get props => [message];
}
