part of 'bookmarks_bloc.dart';

abstract class BookmarksEvent extends Equatable {
  const BookmarksEvent();
  @override
  List<Object?> get props => [];
}

class LoadBookmarksEvent extends BookmarksEvent {}

class ToggleBookmarkEvent extends BookmarksEvent {
  final BookmarkItem item;
  const ToggleBookmarkEvent(this.item);
  @override
  List<Object?> get props => [item];
}

class RemoveBookmarkEvent extends BookmarksEvent {
  final String id;
  const RemoveBookmarkEvent(this.id);
  @override
  List<Object?> get props => [id];
}
