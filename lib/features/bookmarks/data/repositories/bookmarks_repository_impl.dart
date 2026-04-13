import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/bookmark_item.dart';
import '../../domain/repositories/bookmarks_repository.dart';
import '../datasources/bookmarks_local_datasource.dart';

class BookmarksRepositoryImpl implements BookmarksRepository {
  final BookmarksLocalDataSource localDataSource;
  BookmarksRepositoryImpl(this.localDataSource);

  @override
  Future<Either<Failure, List<BookmarkItem>>> getBookmarks() async {
    try {
      return Right(await localDataSource.getBookmarks());
    } on Exception catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> addBookmark(BookmarkItem item) async {
    try {
      await localDataSource.addBookmark(item);
      return const Right(unit);
    } on Exception catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> removeBookmark(String id) async {
    try {
      await localDataSource.removeBookmark(id);
      return const Right(unit);
    } on Exception catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<bool> isBookmarked(String mediaId) =>
      localDataSource.isBookmarked(mediaId);
}
