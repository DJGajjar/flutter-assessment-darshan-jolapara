import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/image_item.dart';
import '../repositories/image_repository.dart';

class GetImagesUseCase {
  final ImageRepository repository;
  const GetImagesUseCase(this.repository);

  Future<Either<Failure, List<ImageItem>>> call({int page = 1, String? tag}) {
    return repository.getImages(page: page, tag: tag);
  }
}
