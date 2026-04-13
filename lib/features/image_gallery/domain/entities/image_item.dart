import 'package:equatable/equatable.dart';

class ImageItem extends Equatable {
  final String id;
  final String url;
  final String thumbnail;
  final String username;
  final String caption;
  final int likes;
  final List<String> tags;
  final int width;
  final int height;

  const ImageItem({
    required this.id,
    required this.url,
    required this.thumbnail,
    required this.username,
    required this.caption,
    required this.likes,
    required this.tags,
    required this.width,
    required this.height,
  });

  double get aspectRatio => width / height;

  @override
  List<Object?> get props => [id, url];
}
