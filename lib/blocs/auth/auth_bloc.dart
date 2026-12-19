import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth_event.dart';
import 'auth_state.dart';
import '../../repositories/auth_repository.dart';
import '../../services/api_service.dart';
import '../../services/connectivity_service.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository repo;
  final ApiService api = ApiService();
  AuthBloc(this.repo) : super(AuthInitial()) {
    on<SignupRequested>(_onSignup);
    on<LoginRequested>(_onLogin);

    on<LoginSuccessEvent>((event, emit) {
      emit(AuthSuccess(event.data, isSignup: false));
    });
  }

  // Future<void> _onSignup(SignupRequested e, Emitter<AuthState> emit) async {
  //   emit(AuthLoading());
  //   try {
  //     final res = await repo.signup(e.body);
  //     emit(AuthSuccess(res));
  //   } catch (err) {
  //     emit(AuthFailure(err.toString()));
  //   }
  // }
  //
  // Future<void> _onLogin(LoginRequested e, Emitter<AuthState> emit) async {
  //   emit(AuthLoading());
  //   try {
  //     final res = await repo.login(e.email, e.password);
  //     if (res['token'] != null) api.setAuthToken(res['token']);
  //     emit(AuthSuccess(res));
  //   } catch (err) {
  //     emit(AuthFailure(err.toString()));
  //   }
  // }

  Future<void> _onSignup(SignupRequested e, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final res = await repo.signup(e.body);
      emit(AuthSuccess(res, isSignup: true)); // ✅ important
    } catch (err) {
      if (ConnectivityService.isNetworkError(err)) {
        emit(AuthFailure(
            'No internet connection. Please check your network and try again.'));
      } else {
        emit(AuthFailure(err.toString()));
      }
    }
  }

  Future<void> _onLogin(LoginRequested e, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final res = await repo.login(e.email, e.password);
      if (res['token'] != null) api.setAuthToken(res['token']);
      emit(AuthSuccess(res)); // default false
    } catch (err) {
      if (ConnectivityService.isNetworkError(err)) {
        emit(AuthFailure(
            'No internet connection. Please check your network and try again.'));
      } else {
        emit(AuthFailure(err.toString()));
      }
    }
  }
}
