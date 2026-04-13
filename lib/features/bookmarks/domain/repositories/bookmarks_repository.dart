import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/bookmark_item.dart';

abstract class BookmarksRepository {
  Future<Either<Failure, List<BookmarkItem>>> getBookmarks();
  Future<Either<Failure, Unit>> addBookmark(BookmarkItem item);
  Future<Either<Failure, Unit>> removeBookmark(String id);
  Future<bool> isBookmarked(String mediaId);
}
