import '../../domain/entities/video_item.dart';

class VideoItemModel extends VideoItem {
  const VideoItemModel({
    required super.id,
    required super.url,
    required super.thumbnail,
    required super.username,
    required super.caption,
    required super.likes,
    required super.comments,
    required super.shares,
    super.isLiked,
    super.tags,
  });

  factory VideoItemModel.fromJson(Map<String, dynamic> json) {
    return VideoItemModel(
      id: json['id'] as String,
      url: json['url'] as String,
      thumbnail: json['thumbnail'] as String,
      username: json['username'] as String,
      caption: json['caption'] as String,
      likes: json['likes'] as int,
      comments: json['comments'] as int,
      shares: json['shares'] as int,
      isLiked: json['isLiked'] as bool? ?? false,
      tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? [],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'url': url,
    'thumbnail': thumbnail,
    'username': username,
    'caption': caption,
    'likes': likes,
    'comments': comments,
    'shares': shares,
    'isLiked': isLiked,
    'tags': tags,
  };
}
