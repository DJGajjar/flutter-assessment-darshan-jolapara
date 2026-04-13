import 'package:dio/dio.dart';
import '../../../../core/utils/mock_data.dart';
import '../models/video_item_model.dart';

abstract class VideoFeedRemoteDataSource {
  Future<List<VideoItemModel>> getVideoFeed({int page = 1});
}

class VideoFeedRemoteDataSourceImpl implements VideoFeedRemoteDataSource {
  final Dio dio;
  VideoFeedRemoteDataSourceImpl(this.dio);

  @override
  Future<List<VideoItemModel>> getVideoFeed({int page = 1}) async {
    // Using mock data — replace with real API call in production
    await Future.delayed(const Duration(milliseconds: 500)); // simulate latency
    return MockData.videos
        .map((json) => VideoItemModel.fromJson(json))
        .toList();
  }
}
