import 'package:equatable/equatable.dart';

class VideoItem extends Equatable {
  final String id;
  final String url;
  final String thumbnail;
  final String username;
  final String caption;
  final int likes;
  final int comments;
  final int shares;
  final bool isLiked;
  final List<String> tags;

  const VideoItem({
    required this.id,
    required this.url,
    required this.thumbnail,
    required this.username,
    required this.caption,
    required this.likes,
    required this.comments,
    required this.shares,
    this.isLiked = false,
    this.tags = const [],
  });

  VideoItem copyWith({
    String? id,
    String? url,
    String? thumbnail,
    String? username,
    String? caption,
    int? likes,
    int? comments,
    int? shares,
    bool? isLiked,
    List<String>? tags,
  }) {
    return VideoItem(
      id: id ?? this.id,
      url: url ?? this.url,
      thumbnail: thumbnail ?? this.thumbnail,
      username: username ?? this.username,
      caption: caption ?? this.caption,
      likes: likes ?? this.likes,
      comments: comments ?? this.comments,
      shares: shares ?? this.shares,
      isLiked: isLiked ?? this.isLiked,
      tags: tags ?? this.tags,
    );
  }

  @override
  List<Object?> get props => [id, url, username, caption, likes, isLiked];
}
