import 'package:equatable/equatable.dart';

abstract class PhotoState extends Equatable { const PhotoState(); @override List<Object?> get props => []; }
class PhotoInitial extends PhotoState{}
class PhotoLoading extends PhotoState{}
class PhotoUploaded extends PhotoState { final dynamic data; const PhotoUploaded(this.data); @override List<Object?> get props => [data];}
class PhotoFailure extends PhotoState { final String error; const PhotoFailure(this.error); @override List<Object?> get props => [error];}
