import 'package:equatable/equatable.dart';

import '../../models/user.dart';

abstract class FeedEvent extends Equatable { const FeedEvent(); }
class LoadFeed extends FeedEvent {
  final int userId;
  const LoadFeed(this.userId);
  @override List<Object?> get props => [userId];
}

// feed_event.dart

// feed_event.dart
class UpdateFilteredFeed extends FeedEvent {
  final List<User> users;
  UpdateFilteredFeed(this.users);

  @override
  List<Object?> get props => [users];
}

class UserStatusUpdated extends FeedEvent {
  final int userId;
  final bool isOnline;
  final String? lastSeen;

  const UserStatusUpdated({
    required this.userId,
    required this.isOnline,
    this.lastSeen,
  });

  @override
  List<Object?> get props => [userId, isOnline, lastSeen];
}

