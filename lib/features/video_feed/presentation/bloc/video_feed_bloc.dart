import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/video_item.dart';
import '../../domain/usecases/get_video_feed_usecase.dart';

part 'video_feed_event.dart';
part 'video_feed_state.dart';

class VideoFeedBloc extends Bloc<VideoFeedEvent, VideoFeedState> {
  final GetVideoFeedUseCase getVideoFeedUseCase;
  int _currentPage = 1;
  List<VideoItem> _videos = [];

  VideoFeedBloc(this.getVideoFeedUseCase) : super(VideoFeedInitial()) {
    on<LoadVideoFeedEvent>(_onLoad);
    on<LoadMoreVideosEvent>(_onLoadMore);
    on<LikeVideoEvent>(_onLike);
    on<ToggleMuteEvent>(_onToggleMute);
  }

  Future<void> _onLoad(
      LoadVideoFeedEvent event, Emitter<VideoFeedState> emit) async {
    emit(VideoFeedLoading());
    _currentPage = 1;
    final result = await getVideoFeedUseCase(page: _currentPage);
    result.fold(
      (failure) => emit(VideoFeedError(failure.message)),
      (videos) {
        _videos = videos;
        emit(VideoFeedLoaded(videos: videos, isMuted: false));
      },
    );
  }

  Future<void> _onLoadMore(
      LoadMoreVideosEvent event, Emitter<VideoFeedState> emit) async {
    if (state is! VideoFeedLoaded) return;
    final current = state as VideoFeedLoaded;
    _currentPage++;
    final result = await getVideoFeedUseCase(page: _currentPage);
    result.fold(
      (_) {}, // Silently fail on load more
      (videos) {
        _videos = [..._videos, ...videos];
        emit(current.copyWith(videos: _videos));
      },
    );
  }

  void _onLike(LikeVideoEvent event, Emitter<VideoFeedState> emit) {
    if (state is! VideoFeedLoaded) return;
    final current = state as VideoFeedLoaded;
    final updated = _videos.map((v) {
      if (v.id == event.videoId) {
        return v.copyWith(
          isLiked: !v.isLiked,
          likes: v.isLiked ? v.likes - 1 : v.likes + 1,
        );
      }
      return v;
    }).toList();
    _videos = updated;
    emit(current.copyWith(videos: updated));
  }

  void _onToggleMute(ToggleMuteEvent event, Emitter<VideoFeedState> emit) {
    if (state is! VideoFeedLoaded) return;
    final current = state as VideoFeedLoaded;
    emit(current.copyWith(isMuted: !current.isMuted));
  }
}
