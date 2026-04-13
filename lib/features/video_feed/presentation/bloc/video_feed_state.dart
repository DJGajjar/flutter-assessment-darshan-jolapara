part of 'video_feed_bloc.dart';

abstract class VideoFeedState extends Equatable {
  const VideoFeedState();
  @override
  List<Object?> get props => [];
}

class VideoFeedInitial extends VideoFeedState {}

class VideoFeedLoading extends VideoFeedState {}

class VideoFeedLoaded extends VideoFeedState {
  final List<VideoItem> videos;
  final bool isMuted;

  const VideoFeedLoaded({required this.videos, this.isMuted = false});

  VideoFeedLoaded copyWith({List<VideoItem>? videos, bool? isMuted}) {
    return VideoFeedLoaded(
      videos: videos ?? this.videos,
      isMuted: isMuted ?? this.isMuted,
    );
  }

  @override
  List<Object?> get props => [videos, isMuted];
}

class VideoFeedError extends VideoFeedState {
  final String message;
  const VideoFeedError(this.message);
  @override
  List<Object?> get props => [message];
}
