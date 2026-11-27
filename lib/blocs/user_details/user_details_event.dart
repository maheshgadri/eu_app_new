import 'package:equatable/equatable.dart';

abstract class UserDetailsEvent extends Equatable {
  const UserDetailsEvent();
}

class LoadUserDetails extends UserDetailsEvent {
  final int userId;
  const LoadUserDetails(this.userId);

  @override
  List<Object?> get props => [userId];
}
