part of 'image_gallery_bloc.dart';

// --- States ---
abstract class ImageGalleryState extends Equatable {
  const ImageGalleryState();
  @override
  List<Object?> get props => [];
}

class ImageGalleryInitial extends ImageGalleryState {}

class ImageGalleryLoading extends ImageGalleryState {}

class ImageGalleryLoaded extends ImageGalleryState {
  final List<ImageItem> images;
  const ImageGalleryLoaded({required this.images});
  @override
  List<Object?> get props => [images];
}

class ImageGalleryError extends ImageGalleryState {
  final String message;
  const ImageGalleryError(this.message);
  @override
  List<Object?> get props => [message];
}
