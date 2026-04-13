import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/bookmark_item.dart';
import '../repositories/bookmarks_repository.dart';

// class GetBookmarksUseCase {
//   final BookmarksRepository repository;
//   const GetBookmarksUseCase(this.repository);
//   Future<Either<Failure, List<BookmarkItem>>> call() => repository.getBookmarks();
// }

class ToggleBookmarkUseCase {
  final BookmarksRepository repository;
  const ToggleBookmarkUseCase(this.repository);

  Future<Either<Failure, bool>> call(BookmarkItem item) async {
    final already = await repository.isBookmarked(item.mediaId);
    if (already) {
      final result = await repository.removeBookmark(item.id);
      return result.map((_) => false);
    } else {
      final result = await repository.addBookmark(item);
      return result.map((_) => true);
    }
  }
}
