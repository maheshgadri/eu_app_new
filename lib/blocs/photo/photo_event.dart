import 'package:equatable/equatable.dart';
import 'dart:io';

abstract class PhotoEvent extends Equatable { const PhotoEvent(); }
class UploadPhotosRequested extends PhotoEvent {
  final int userId;
  final List<File> files;
  final bool replace; // replace existing photos (used during onboarding)
  const UploadPhotosRequested(this.userId, this.files, {this.replace = false});
  @override List<Object?> get props => [userId, files, replace];
}
