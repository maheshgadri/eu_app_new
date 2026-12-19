import 'package:flutter_bloc/flutter_bloc.dart';
import '../../repositories/user_repository.dart';
import '../../services/connectivity_service.dart';
import 'user_details_event.dart';
import 'user_details_state.dart';


class UserDetailsBloc extends Bloc<UserDetailsEvent, UserDetailsState> {
  final UserRepository repository;

  UserDetailsBloc(this.repository) : super(UserDetailsInitial()) {
    on<LoadUserDetails>(_loadUser);
  }

  Future<void> _loadUser(
      LoadUserDetails event, Emitter<UserDetailsState> emit) async {
    emit(UserDetailsLoading());
    try {
      final user = await repository.getUserById(event.userId);
      emit(UserDetailsLoaded(user));
    } catch (e) {
      if (ConnectivityService.isNetworkError(e)) {
        ConnectivityService().markOffline();
        emit(UserDetailsError("offline"));
      } else {
        emit(UserDetailsError("Failed to load user details"));
      }
    }
  }
}
