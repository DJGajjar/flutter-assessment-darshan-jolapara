import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/bookmark_item.dart';
import '../../domain/usecases/get_bookmarks_usecase.dart';
import '../../domain/usecases/toggle_bookmark_usecase.dart';

part 'bookmarks_event.dart';
part 'bookmarks_state.dart';

class BookmarksBloc extends Bloc<BookmarksEvent, BookmarksState> {
  final GetBookmarksUseCase getBookmarks;
  final ToggleBookmarkUseCase toggleBookmark;

  BookmarksBloc(this.getBookmarks, this.toggleBookmark)
      : super(BookmarksInitial()) {
    on<LoadBookmarksEvent>(_onLoad);
    on<ToggleBookmarkEvent>(_onToggle);
    on<RemoveBookmarkEvent>(_onRemove);
  }

  Future<void> _onLoad(LoadBookmarksEvent event, Emitter<BookmarksState> emit) async {
    emit(BookmarksLoading());
    final result = await getBookmarks();
    result.fold(
          (f) => emit(BookmarksError(f.message)),
          (items) => emit(BookmarksLoaded(items: items)),
    );
  }

  Future<void> _onToggle(ToggleBookmarkEvent event, Emitter<BookmarksState> emit) async {
    await toggleBookmark(event.item);
    add(LoadBookmarksEvent());
  }

  Future<void> _onRemove(RemoveBookmarkEvent event, Emitter<BookmarksState> emit) async {
    if (state is! BookmarksLoaded) return;
    final current = state as BookmarksLoaded;
    final updated = current.items.where((i) => i.id != event.id).toList();
    emit(current.copyWith(items: updated));
    // Persist removal
    add(ToggleBookmarkEvent(
      current.items.firstWhere((i) => i.id == event.id),
    ));
  }
}

