import 'package:equatable/equatable.dart';
import '../../models/user.dart';

abstract class UserDetailsState extends Equatable {
  const UserDetailsState();
}

class UserDetailsInitial extends UserDetailsState {
  @override
  List<Object?> get props => [];
}

class UserDetailsLoading extends UserDetailsState {
  @override
  List<Object?> get props => [];
}

class UserDetailsLoaded extends UserDetailsState {
  final User user;
  const UserDetailsLoaded(this.user);

  @override
  List<Object?> get props => [user];
}

class UserDetailsError extends UserDetailsState {
  final String message;
  const UserDetailsError(this.message);

  @override
  List<Object?> get props => [message];
}
