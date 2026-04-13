import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/video_item.dart';

abstract class VideoFeedRepository {
  Future<Either<Failure, List<VideoItem>>> getVideoFeed({int page = 1});
}
