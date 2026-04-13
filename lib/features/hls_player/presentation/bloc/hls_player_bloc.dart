import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:video_player/video_player.dart';

part 'hls_player_event.dart';
part 'hls_player_state.dart';

class HlsPlayerBloc extends Bloc<HlsPlayerEvent, HlsPlayerState> {
  VideoPlayerController? _controller;
  int _retryCount = 0;
  static const _maxRetries = 3;

  HlsPlayerBloc() : super(HlsPlayerInitial()) {
    on<InitializeHlsPlayerEvent>(_onInit);
    on<PlayPauseEvent>(_onPlayPause);
    on<SeekEvent>(_onSeek);
    on<SetVolumeEvent>(_onSetVolume);
    on<RetryStreamEvent>(_onRetry);
    on<DisposePlayerEvent>(_onDispose);
    on<PlayerTickEvent>(_onTick);
  }

  Future<void> _onInit(
      InitializeHlsPlayerEvent event, Emitter<HlsPlayerState> emit) async {
    emit(HlsPlayerLoading());
    try {
      await _controller?.dispose();
      _controller = VideoPlayerController.networkUrl(
        Uri.parse(event.url),
        httpHeaders: {'Accept': 'application/x-mpegURL, */*'},
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: false),
      );
      await _controller!.initialize();
      _controller!.addListener(() {
        if (_controller!.value.hasError) {
          add(RetryStreamEvent(url: event.url));
        }
      });
      await _controller!.play();
      _retryCount = 0;

      // Detect if live stream (no end duration in HLS = live)
      final isLive = _controller!.value.duration == Duration.zero ||
          _controller!.value.duration.inSeconds > 86000;

      emit(HlsPlayerPlaying(
        controller: _controller!,
        isLive: isLive,
        streamUrl: event.url,
        title: event.title,
        isMuted: false,
      ));
    } catch (e) {
      emit(HlsPlayerError('Failed to load stream: $e'));
    }
  }

  void _onPlayPause(PlayPauseEvent event, Emitter<HlsPlayerState> emit) {
    if (state is! HlsPlayerPlaying) return;
    final current = state as HlsPlayerPlaying;
    if (_controller == null) return;
    if (_controller!.value.isPlaying) {
      _controller!.pause();
    } else {
      _controller!.play();
    }
    emit(current.copyWith(isPlaying: !_controller!.value.isPlaying));
  }

  Future<void> _onSeek(SeekEvent event, Emitter<HlsPlayerState> emit) async {
    await _controller?.seekTo(event.position);
  }

  void _onSetVolume(SetVolumeEvent event, Emitter<HlsPlayerState> emit) {
    if (state is! HlsPlayerPlaying) return;
    _controller?.setVolume(event.volume);
    final current = state as HlsPlayerPlaying;
    emit(current.copyWith(isMuted: event.volume == 0));
  }

  Future<void> _onRetry(
      RetryStreamEvent event, Emitter<HlsPlayerState> emit) async {
    if (_retryCount >= _maxRetries) {
      emit(const HlsPlayerError('Stream failed after 3 retries'));
      return;
    }
    _retryCount++;
    // Exponential back-off
    await Future.delayed(Duration(milliseconds: 300 * _retryCount));
    add(InitializeHlsPlayerEvent(url: event.url, title: 'Stream'));
  }

  void _onTick(PlayerTickEvent event, Emitter<HlsPlayerState> emit) {
    if (state is HlsPlayerPlaying && _controller != null) {
      final current = state as HlsPlayerPlaying;
      emit(current.copyWith(
        position: _controller!.value.position,
        duration: _controller!.value.duration,
        isBuffering: _controller!.value.isBuffering,
        buffered: _controller!.value.buffered,
      ));
    }
  }

  Future<void> _onDispose(
      DisposePlayerEvent event, Emitter<HlsPlayerState> emit) async {
    await _controller?.dispose();
    _controller = null;
    emit(HlsPlayerInitial());
  }

  @override
  Future<void> close() async {
    await _controller?.dispose();
    return super.close();
  }
}
