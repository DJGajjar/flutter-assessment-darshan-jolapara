import 'dart:convert';
import 'package:hive/hive.dart';
import '../../domain/entities/bookmark_item.dart';

abstract class BookmarksLocalDataSource {
  Future<List<BookmarkItem>> getBookmarks();
  Future<void> addBookmark(BookmarkItem item);
  Future<void> removeBookmark(String id);
  Future<bool> isBookmarked(String mediaId);
}

class BookmarksLocalDataSourceImpl implements BookmarksLocalDataSource {
  final Box bookmarksBox;
  final Box downloadsBox;

  BookmarksLocalDataSourceImpl(this.bookmarksBox, this.downloadsBox);

  @override
  Future<List<BookmarkItem>> getBookmarks() async {
    return bookmarksBox.values
        .map((raw) => BookmarkItem.fromJson(
            Map<String, dynamic>.from(jsonDecode(raw as String))))
        .toList()
      ..sort((a, b) => b.savedAt.compareTo(a.savedAt));
  }

  @override
  Future<void> addBookmark(BookmarkItem item) async {
    await bookmarksBox.put(item.id, jsonEncode(item.toJson()));
  }

  @override
  Future<void> removeBookmark(String id) async {
    await bookmarksBox.delete(id);
  }

  @override
  Future<bool> isBookmarked(String mediaId) async {
    return bookmarksBox.values.any((raw) {
      final map = Map<String, dynamic>.from(jsonDecode(raw as String));
      return map['mediaId'] == mediaId;
    });
  }
}
