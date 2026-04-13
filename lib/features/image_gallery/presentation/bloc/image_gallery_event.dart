part of 'image_gallery_bloc.dart';

abstract class ImageGalleryEvent extends Equatable {
  const ImageGalleryEvent();
  @override
  List<Object?> get props => [];
}

class LoadImagesEvent extends ImageGalleryEvent {
  final String? tag;
  const LoadImagesEvent({this.tag});
  @override
  List<Object?> get props => [tag];
}
