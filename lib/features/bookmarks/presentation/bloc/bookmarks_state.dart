part of 'bookmarks_bloc.dart';

// --- States ---
abstract class BookmarksState extends Equatable {
  const BookmarksState();
  @override
  List<Object?> get props => [];
}

class BookmarksInitial extends BookmarksState {}

class BookmarksLoading extends BookmarksState {}

class BookmarksLoaded extends BookmarksState {
  final List<BookmarkItem> items;
  const BookmarksLoaded({required this.items});

  BookmarksLoaded copyWith({List<BookmarkItem>? items}) =>
      BookmarksLoaded(items: items ?? this.items);

  @override
  List<Object?> get props => [items];
}

class BookmarksError extends BookmarksState {
  final String message;
  const BookmarksError(this.message);
  @override
  List<Object?> get props => [message];
}
