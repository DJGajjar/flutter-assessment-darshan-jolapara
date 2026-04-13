import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:reel_flow/core/error/failures.dart';
import 'package:reel_flow/features/video_feed/domain/entities/video_item.dart';
import 'package:reel_flow/features/video_feed/domain/usecases/get_video_feed_usecase.dart';
import 'package:reel_flow/features/video_feed/presentation/bloc/video_feed_bloc.dart';

class MockGetVideoFeedUseCase extends Mock implements GetVideoFeedUseCase {}

const tVideoItem = VideoItem(
  id: 'v1',
  url: 'https://example.com/video.m3u8',
  thumbnail: 'https://example.com/thumb.jpg',
  username: '@testuser',
  caption: 'Test caption',
  likes: 100,
  comments: 10,
  shares: 5,
);

void main() {
  late VideoFeedBloc bloc;
  late MockGetVideoFeedUseCase mockUseCase;

  setUp(() {
    mockUseCase = MockGetVideoFeedUseCase();
    bloc = VideoFeedBloc(mockUseCase);
  });

  tearDown(() => bloc.close());

  group('VideoFeedBloc', () {
    test('initial state is VideoFeedInitial', () {
      expect(bloc.state, isA<VideoFeedInitial>());
    });

    blocTest<VideoFeedBloc, VideoFeedState>(
      'emits [Loading, Loaded] when LoadVideoFeedEvent succeeds',
      build: () {
        when(() => mockUseCase(page: any(named: 'page')))
            .thenAnswer((_) async => const Right([tVideoItem]));
        return bloc;
      },
      act: (b) => b.add(LoadVideoFeedEvent()),
      expect: () => [
        isA<VideoFeedLoading>(),
        isA<VideoFeedLoaded>(),
      ],
    );

    blocTest<VideoFeedBloc, VideoFeedState>(
      'emits [Loading, Error] when LoadVideoFeedEvent fails',
      build: () {
        when(() => mockUseCase(page: any(named: 'page')))
            .thenAnswer((_) async => const Left(NetworkFailure('No internet')));
        return bloc;
      },
      act: (b) => b.add(LoadVideoFeedEvent()),
      expect: () => [
        isA<VideoFeedLoading>(),
        isA<VideoFeedError>(),
      ],
    );

    blocTest<VideoFeedBloc, VideoFeedState>(
      'LikeVideoEvent toggles isLiked and updates count',
      build: () {
        when(() => mockUseCase(page: any(named: 'page')))
            .thenAnswer((_) async => const Right([tVideoItem]));
        return bloc;
      },
      seed: () => const VideoFeedLoaded(
        videos: [tVideoItem],
        isMuted: false,
      ),
      act: (b) => b.add(LikeVideoEvent('v1')),
      expect: () => [
        isA<VideoFeedLoaded>().having(
          (s) => s.videos.first.isLiked,
          'isLiked',
          true,
        ),
      ],
    );

    blocTest<VideoFeedBloc, VideoFeedState>(
      'ToggleMuteEvent toggles isMuted',
      build: () => bloc,
      seed: () => const VideoFeedLoaded(videos: [tVideoItem], isMuted: false),
      act: (b) => b.add(ToggleMuteEvent()),
      expect: () => [
        isA<VideoFeedLoaded>().having((s) => s.isMuted, 'isMuted', true),
      ],
    );
  });
}
