part of 'hls_player_bloc.dart';

abstract class HlsPlayerState extends Equatable {
  const HlsPlayerState();
  @override
  List<Object?> get props => [];
}

class HlsPlayerInitial extends HlsPlayerState {}

class HlsPlayerLoading extends HlsPlayerState {}

class HlsPlayerPlaying extends HlsPlayerState {
  final VideoPlayerController controller;
  final bool isLive;
  final String streamUrl;
  final String title;
  final bool isMuted;
  final bool isBuffering;
  final Duration position;
  final Duration duration;
  final List<DurationRange> buffered;

  const HlsPlayerPlaying({
    required this.controller,
    required this.isLive,
    required this.streamUrl,
    required this.title,
    this.isMuted = false,
    this.isBuffering = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.buffered = const [],
  });

  bool get isPlaying => controller.value.isPlaying;

  HlsPlayerPlaying copyWith({
    VideoPlayerController? controller,
    bool? isLive,
    String? streamUrl,
    String? title,
    bool? isMuted,
    bool? isBuffering,
    bool? isPlaying,
    Duration? position,
    Duration? duration,
    List<DurationRange>? buffered,
  }) {
    return HlsPlayerPlaying(
      controller: controller ?? this.controller,
      isLive: isLive ?? this.isLive,
      streamUrl: streamUrl ?? this.streamUrl,
      title: title ?? this.title,
      isMuted: isMuted ?? this.isMuted,
      isBuffering: isBuffering ?? this.isBuffering,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      buffered: buffered ?? this.buffered,
    );
  }

  @override
  List<Object?> get props =>
      [isLive, streamUrl, title, isMuted, isBuffering, position, duration];
}

class HlsPlayerError extends HlsPlayerState {
  final String message;
  const HlsPlayerError(this.message);
  @override
  List<Object?> get props => [message];
}
