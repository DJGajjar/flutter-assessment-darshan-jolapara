import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/video_item.dart';
import '../repositories/video_feed_repository.dart';

class GetVideoFeedUseCase {
  final VideoFeedRepository repository;
  const GetVideoFeedUseCase(this.repository);

  Future<Either<Failure, List<VideoItem>>> call({int page = 1}) {
    return repository.getVideoFeed(page: page);
  }
}
