import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';
import 'package:rxdart/rxdart.dart';
import '../../../video_feed/domain/usecases/get_video_feed_usecase.dart';
import '../../../video_feed/domain/entities/video_item.dart';
import '../../../image_gallery/domain/usecases/get_images_usecase.dart';
import '../../../image_gallery/domain/entities/image_item.dart';

part 'explore_event.dart';
part 'explore_state.dart';

class ExploreBloc extends Bloc<ExploreEvent, ExploreState> {
  final GetVideoFeedUseCase getVideos;
  final GetImagesUseCase getImages;
  final Box filtersBox;

  List<VideoItem> _allVideos = [];
  List<ImageItem> _allImages = [];

  ExploreBloc(this.getVideos, this.getImages, this.filtersBox)
      : super(ExploreInitial()) {
    on<LoadExploreEvent>(_onLoad);
    on<SearchChangedEvent>(
      _onSearch,
      transformer: (events, mapper) => events
          .debounceTime(const Duration(milliseconds: 300))
          .switchMap(mapper),
    );
    on<FilterByTagEvent>(_onFilter);
    on<ToggleViewModeEvent>(_onToggleView);
  }

  Future<void> _onLoad(
      LoadExploreEvent event, Emitter<ExploreState> emit) async {
    emit(ExploreLoading());
    final savedTag = filtersBox.get('lastTag', defaultValue: 'All') as String;
    final vRes = await getVideos();
    final iRes = await getImages();
    vRes.fold((_) {}, (v) => _allVideos = v);
    iRes.fold((_) {}, (i) => _allImages = i);
    emit(ExploreLoaded(
      videos: _allVideos,
      images: _allImages,
      activeTag: savedTag,
      query: '',
      isGridView: true,
    ));
  }

  void _onSearch(SearchChangedEvent event, Emitter<ExploreState> emit) {
    if (state is! ExploreLoaded) return;
    final current = state as ExploreLoaded;
    final q = event.query.toLowerCase();
    final filteredVideos = q.isEmpty
        ? _allVideos
        : _allVideos
            .where((v) =>
                v.username.toLowerCase().contains(q) ||
                v.caption.toLowerCase().contains(q))
            .toList();
    final filteredImages = q.isEmpty
        ? _allImages
        : _allImages
            .where((i) =>
                i.username.toLowerCase().contains(q) ||
                i.caption.toLowerCase().contains(q))
            .toList();
    emit(current.copyWith(
      videos: filteredVideos,
      images: filteredImages,
      query: event.query,
    ));
  }

  void _onFilter(FilterByTagEvent event, Emitter<ExploreState> emit) {
    if (state is! ExploreLoaded) return;
    final current = state as ExploreLoaded;
    filtersBox.put('lastTag', event.tag);
    final filteredVideos = event.tag == 'All'
        ? _allVideos
        : _allVideos.where((v) => v.tags.contains(event.tag)).toList();
    final filteredImages = event.tag == 'All'
        ? _allImages
        : _allImages.where((i) => i.tags.contains(event.tag)).toList();
    emit(current.copyWith(
      videos: filteredVideos,
      images: filteredImages,
      activeTag: event.tag,
    ));
  }

  void _onToggleView(ToggleViewModeEvent event, Emitter<ExploreState> emit) {
    if (state is! ExploreLoaded) return;
    final current = state as ExploreLoaded;
    emit(current.copyWith(isGridView: !current.isGridView));
  }
}
