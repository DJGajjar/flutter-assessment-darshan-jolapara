import 'package:dio/dio.dart';
import '../../../../core/utils/mock_data.dart';
import '../../domain/entities/image_item.dart';

abstract class ImageRemoteDataSource {
  Future<List<ImageItem>> getImages({int page = 1, String? tag});
}

class ImageRemoteDataSourceImpl implements ImageRemoteDataSource {
  final Dio dio;
  ImageRemoteDataSourceImpl(this.dio);

  @override
  Future<List<ImageItem>> getImages({int page = 1, String? tag}) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final all = MockData.images
        .map((j) => ImageItem(
              id: j['id'] as String,
              url: j['url'] as String,
              thumbnail: j['thumbnail'] as String,
              username: j['username'] as String,
              caption: j['caption'] as String,
              likes: j['likes'] as int,
              tags: (j['tags'] as List<dynamic>).cast<String>(),
              width: j['width'] as int,
              height: j['height'] as int,
            ))
        .toList();

    if (tag != null && tag != 'All') {
      return all.where((img) => img.tags.contains(tag)).toList();
    }
    return all;
  }
}
