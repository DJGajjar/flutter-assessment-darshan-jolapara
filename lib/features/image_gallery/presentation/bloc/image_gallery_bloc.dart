import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/image_item.dart';
import '../../domain/usecases/get_images_usecase.dart';

part 'image_gallery_event.dart';
part 'image_gallery_state.dart';

class ImageGalleryBloc extends Bloc<ImageGalleryEvent, ImageGalleryState> {
  final GetImagesUseCase getImagesUseCase;

  ImageGalleryBloc(this.getImagesUseCase) : super(ImageGalleryInitial()) {
    on<LoadImagesEvent>(_onLoad);
  }

  Future<void> _onLoad(
      LoadImagesEvent event, Emitter<ImageGalleryState> emit) async {
    emit(ImageGalleryLoading());
    final result = await getImagesUseCase(tag: event.tag);
    result.fold(
      (f) => emit(ImageGalleryError(f.message)),
      (imgs) => emit(ImageGalleryLoaded(images: imgs)),
    );
  }
}
