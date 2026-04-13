import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/bookmark_item.dart';
import '../repositories/bookmarks_repository.dart';

class GetBookmarksUseCase {
  final BookmarksRepository repository;
  const GetBookmarksUseCase(this.repository);
  Future<Either<Failure, List<BookmarkItem>>> call() =>
      repository.getBookmarks();
}
