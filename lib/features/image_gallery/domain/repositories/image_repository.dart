import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/image_item.dart';

abstract class ImageRepository {
  Future<Either<Failure, List<ImageItem>>> getImages(
      {int page = 1, String? tag});
}
