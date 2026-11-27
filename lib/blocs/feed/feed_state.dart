import 'package:equatable/equatable.dart';
import '../../models/user.dart';

abstract class FeedState extends Equatable { const FeedState(); @override List<Object?> get props => [];}
class FeedInitial extends FeedState{}
class FeedLoading extends FeedState{}
class FeedLoaded extends FeedState { final List<User> users; const FeedLoaded(this.users); @override List<Object?> get props => [users];}
class FeedFailure extends FeedState { final String error; const FeedFailure(this.error); @override List<Object?> get props => [error];}
