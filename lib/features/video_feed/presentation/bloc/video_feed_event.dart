part of 'video_feed_bloc.dart';

abstract class VideoFeedEvent extends Equatable {
  const VideoFeedEvent();
  @override
  List<Object?> get props => [];
}

class LoadVideoFeedEvent extends VideoFeedEvent {}

class LoadMoreVideosEvent extends VideoFeedEvent {}

class LikeVideoEvent extends VideoFeedEvent {
  final String videoId;
  const LikeVideoEvent(this.videoId);
  @override
  List<Object?> get props => [videoId];
}

class ToggleMuteEvent extends VideoFeedEvent {}
