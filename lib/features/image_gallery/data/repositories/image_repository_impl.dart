import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/image_item.dart';
import '../../domain/repositories/image_repository.dart';
import '../datasources/image_remote_datasource.dart';

class ImageRepositoryImpl implements ImageRepository {
  final ImageRemoteDataSource remoteDataSource;
  ImageRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, List<ImageItem>>> getImages(
      {int page = 1, String? tag}) async {
    try {
      final images = await remoteDataSource.getImages(page: page, tag: tag);
      return Right(images);
    } on Exception catch (e) {
      return Left(NetworkFailure(e.toString()));
    }
  }
}
