import 'package:flutter_bloc/flutter_bloc.dart';
import 'feed_event.dart';
import 'feed_state.dart';
import '../../repositories/feed_repository.dart';

class FeedBloc extends Bloc<FeedEvent, FeedState> {
  final FeedRepository repo;
  FeedBloc(this.repo) : super(FeedInitial()) {
    on<LoadFeed>(_onLoad);
    on<UpdateFilteredFeed>((event, emit) {
      emit(FeedLoaded(event.users));
    });
  }


  Future<void> _onLoad(LoadFeed e, Emitter<FeedState> emit) async {
    emit(FeedLoading());
    try {
      final users = await repo.fetchFeed(e.userId);
      emit(FeedLoaded(users));
    } catch (err) {
      emit(FeedFailure(err.toString()));
    }
  }
}
