import 'package:flutter_bloc/flutter_bloc.dart';
import 'photo_event.dart';
import 'photo_state.dart';
import '../../repositories/photo_repository.dart';

class PhotoBloc extends Bloc<PhotoEvent, PhotoState> {
  final PhotoRepository repo;
  PhotoBloc(this.repo) : super(PhotoInitial()) {
    on<UploadPhotosRequested>(_onUpload);
  }

  Future<void> _onUpload(UploadPhotosRequested e, Emitter<PhotoState> emit) async {
    emit(PhotoLoading());
    try {
      final res = await repo.uploadPhotos(e.userId, e.files, replace: e.replace);
      emit(PhotoUploaded(res));
    } catch (err) {
      emit(PhotoFailure(err.toString()));
    }
  }
}
