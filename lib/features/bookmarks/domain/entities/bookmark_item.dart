import 'package:equatable/equatable.dart';

enum BookmarkType { video, image }

class BookmarkItem extends Equatable {
  final String id;
  final String mediaId;
  final BookmarkType type;
  final String thumbnailUrl;
  final String title;
  final DateTime savedAt;
  final bool isDownloaded;
  final String? localPath;

  const BookmarkItem({
    required this.id,
    required this.mediaId,
    required this.type,
    required this.thumbnailUrl,
    required this.title,
    required this.savedAt,
    this.isDownloaded = false,
    this.localPath,
  });

  BookmarkItem copyWith({
    bool? isDownloaded,
    String? localPath,
  }) =>
      BookmarkItem(
        id: id,
        mediaId: mediaId,
        type: type,
        thumbnailUrl: thumbnailUrl,
        title: title,
        savedAt: savedAt,
        isDownloaded: isDownloaded ?? this.isDownloaded,
        localPath: localPath ?? this.localPath,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'mediaId': mediaId,
        'type': type.name,
        'thumbnailUrl': thumbnailUrl,
        'title': title,
        'savedAt': savedAt.toIso8601String(),
        'isDownloaded': isDownloaded,
        'localPath': localPath,
      };

  factory BookmarkItem.fromJson(Map<String, dynamic> json) => BookmarkItem(
        id: json['id'] as String,
        mediaId: json['mediaId'] as String,
        type: BookmarkType.values.firstWhere((e) => e.name == json['type']),
        thumbnailUrl: json['thumbnailUrl'] as String,
        title: json['title'] as String,
        savedAt: DateTime.parse(json['savedAt'] as String),
        isDownloaded: json['isDownloaded'] as bool? ?? false,
        localPath: json['localPath'] as String?,
      );

  @override
  List<Object?> get props => [id, mediaId, isDownloaded];
}
