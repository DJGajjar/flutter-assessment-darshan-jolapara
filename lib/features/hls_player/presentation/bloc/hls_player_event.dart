part of 'hls_player_bloc.dart';

abstract class HlsPlayerEvent extends Equatable {
  const HlsPlayerEvent();
  @override
  List<Object?> get props => [];
}

class InitializeHlsPlayerEvent extends HlsPlayerEvent {
  final String url;
  final String title;
  const InitializeHlsPlayerEvent({required this.url, required this.title});
  @override
  List<Object?> get props => [url, title];
}

class PlayPauseEvent extends HlsPlayerEvent {}

class SeekEvent extends HlsPlayerEvent {
  final Duration position;
  const SeekEvent(this.position);
  @override
  List<Object?> get props => [position];
}

class SetVolumeEvent extends HlsPlayerEvent {
  final double volume;
  const SetVolumeEvent(this.volume);
  @override
  List<Object?> get props => [volume];
}

class RetryStreamEvent extends HlsPlayerEvent {
  final String url;
  const RetryStreamEvent({required this.url});
  @override
  List<Object?> get props => [url];
}

class DisposePlayerEvent extends HlsPlayerEvent {}

class PlayerTickEvent extends HlsPlayerEvent {}
