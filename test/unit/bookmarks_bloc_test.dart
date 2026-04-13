import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:reel_flow/features/bookmarks/domain/entities/bookmark_item.dart';
import 'package:reel_flow/features/bookmarks/domain/usecases/get_bookmarks_usecase.dart';
import 'package:reel_flow/features/bookmarks/domain/usecases/toggle_bookmark_usecase.dart';
import 'package:reel_flow/features/bookmarks/presentation/bloc/bookmarks_bloc.dart';

class MockGetBookmarksUseCase extends Mock implements GetBookmarksUseCase {}

class MockToggleBookmarkUseCase extends Mock implements ToggleBookmarkUseCase {}

final tBookmark = BookmarkItem(
  id: 'bm1',
  mediaId: 'v1',
  type: BookmarkType.video,
  thumbnailUrl: 'https://example.com/thumb.jpg',
  title: '@testuser',
  savedAt: DateTime(2024, 1, 1),
);

void main() {
  late BookmarksBloc bloc;
  late MockGetBookmarksUseCase mockGet;
  late MockToggleBookmarkUseCase mockToggle;

  setUpAll(() {
    registerFallbackValue(tBookmark);
  });

  setUp(() {
    mockGet = MockGetBookmarksUseCase();
    mockToggle = MockToggleBookmarkUseCase();
    bloc = BookmarksBloc(mockGet, mockToggle);
  });

  tearDown(() => bloc.close());

  group('BookmarksBloc', () {
    test('initial state is BookmarksInitial', () {
      expect(bloc.state, isA<BookmarksInitial>());
    });

    blocTest<BookmarksBloc, BookmarksState>(
      'emits [Loading, Loaded] on LoadBookmarksEvent',
      build: () {
        when(() => mockGet()).thenAnswer((_) async => Right([tBookmark]));
        return bloc;
      },
      act: (b) => b.add(LoadBookmarksEvent()),
      expect: () => [
        isA<BookmarksLoading>(),
        isA<BookmarksLoaded>().having(
          (s) => s.items.length,
          'items length',
          1,
        ),
      ],
    );

    blocTest<BookmarksBloc, BookmarksState>(
      'RemoveBookmarkEvent removes item from loaded list',
      build: () {
        when(() => mockToggle(any()))
            .thenAnswer((_) async => const Right(false));
        when(() => mockGet()).thenAnswer((_) async => const Right([]));
        return bloc;
      },
      seed: () => BookmarksLoaded(items: [tBookmark]),
      act: (b) => b.add(RemoveBookmarkEvent('bm1')),
      expect: () => [
        isA<BookmarksLoaded>().having(
          (s) => s.items,
          'items',
          isEmpty,
        ),
        isA<BookmarksLoading>(),
        isA<BookmarksLoaded>(),
      ],
    );
  });
}
