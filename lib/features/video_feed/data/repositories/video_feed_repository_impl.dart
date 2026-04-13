import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/video_item.dart';
import '../../domain/repositories/video_feed_repository.dart';
import '../datasources/video_feed_remote_datasource.dart';

class VideoFeedRepositoryImpl implements VideoFeedRepository {
  final VideoFeedRemoteDataSource remoteDataSource;

  VideoFeedRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, List<VideoItem>>> getVideoFeed({int page = 1}) async {
    try {
      final videos = await remoteDataSource.getVideoFeed(page: page);
      return Right(videos);
    } on Exception catch (e) {
      return Left(NetworkFailure(e.toString()));
    }
  }
}
