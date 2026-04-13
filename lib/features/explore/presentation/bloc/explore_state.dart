part of 'explore_bloc.dart';

// --- Events ---
abstract class ExploreEvent extends Equatable {
  const ExploreEvent();
  @override
  List<Object?> get props => [];
}

class LoadExploreEvent extends ExploreEvent {}

class SearchChangedEvent extends ExploreEvent {
  final String query;
  const SearchChangedEvent(this.query);
  @override
  List<Object?> get props => [query];
}

class FilterByTagEvent extends ExploreEvent {
  final String tag;
  const FilterByTagEvent(this.tag);
  @override
  List<Object?> get props => [tag];
}

class ToggleViewModeEvent extends ExploreEvent {}

// --- States ---
abstract class ExploreState extends Equatable {
  const ExploreState();
  @override
  List<Object?> get props => [];
}

class ExploreInitial extends ExploreState {}

class ExploreLoading extends ExploreState {}

class ExploreLoaded extends ExploreState {
  final List<VideoItem> videos;
  final List<ImageItem> images;
  final String activeTag;
  final String query;
  final bool isGridView;

  const ExploreLoaded({
    required this.videos,
    required this.images,
    required this.activeTag,
    required this.query,
    required this.isGridView,
  });

  ExploreLoaded copyWith({
    List<VideoItem>? videos,
    List<ImageItem>? images,
    String? activeTag,
    String? query,
    bool? isGridView,
  }) =>
      ExploreLoaded(
        videos: videos ?? this.videos,
        images: images ?? this.images,
        activeTag: activeTag ?? this.activeTag,
        query: query ?? this.query,
        isGridView: isGridView ?? this.isGridView,
      );

  @override
  List<Object?> get props => [videos, images, activeTag, query, isGridView];
}

class ExploreError extends ExploreState {
  final String message;
  const ExploreError(this.message);
  @override
  List<Object?> get props => [message];
}
