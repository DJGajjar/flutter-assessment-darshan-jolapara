/*import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/player/video_player_manager.dart';
import '../bloc/video_feed_bloc.dart';
import '../widgets/video_feed_item.dart';

class VideoFeedPage extends StatefulWidget {
  final String? deepLinkVideoId;
  const VideoFeedPage({super.key, this.deepLinkVideoId});

  @override
  State<VideoFeedPage> createState() => _VideoFeedPageState();
}

class _VideoFeedPageState extends State<VideoFeedPage>
    with WidgetsBindingObserver {
  final PageController _pageController = PageController();
  final VideoPlayerManager _playerManager = VideoPlayerManager();
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _playerManager.pauseAll();
    } else if (state == AppLifecycleState.resumed) {
      _playerManager.resumeCurrent();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageController.dispose();
    _playerManager.disposeAll();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<VideoFeedBloc>()..add(LoadVideoFeedEvent()),
      child: BlocBuilder<VideoFeedBloc, VideoFeedState>(
        builder: (context, state) {
          if (state is VideoFeedLoading) {
            return const Scaffold(
              backgroundColor: Colors.black,
              body: Center(
                  child: CircularProgressIndicator(color: Color(0xFFFF2D55))),
            );
          }
          if (state is VideoFeedError) {
            return Scaffold(
              backgroundColor: Colors.black,
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline,
                        color: Colors.white, size: 48),
                    const SizedBox(height: 16),
                    Text(state.message,
                        style: const TextStyle(color: Colors.white)),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context
                          .read<VideoFeedBloc>()
                          .add(LoadVideoFeedEvent()),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }
          if (state is VideoFeedLoaded) {
            final urls = state.videos.map((v) => v.url).toList();
            return Scaffold(
              backgroundColor: Colors.black,
              extendBodyBehindAppBar: true,
              appBar: AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                title: const Text(
                  'ReelFlow',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
                centerTitle: true,
                actions: [
                  IconButton(
                    icon: Icon(
                      state.isMuted ? Icons.volume_off : Icons.volume_up,
                      color: Colors.white,
                    ),
                    onPressed: () =>
                        context.read<VideoFeedBloc>().add(ToggleMuteEvent()),
                  ),
                ],
              ),
              body: PageView.builder(
                controller: _pageController,
                scrollDirection: Axis.vertical,
                itemCount: state.videos.length,
                onPageChanged: (index) {
                  setState(() => _currentIndex = index);
                  _playerManager.setCurrentIndex(index, urls);
                  // Load more when near end
                  if (index >= state.videos.length - 2) {
                    context.read<VideoFeedBloc>().add(LoadMoreVideosEvent());
                  }
                },
                itemBuilder: (context, index) {
                  final video = state.videos[index];
                  return VideoFeedItem(
                    video: video,
                    playerManager: _playerManager,
                    index: index,
                    isMuted: state.isMuted,
                    isActive: index == _currentIndex,
                    onLike: () => context
                        .read<VideoFeedBloc>()
                        .add(LikeVideoEvent(video.id)),
                  );
                },
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}*/

/*import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/player/video_player_manager.dart';
import '../bloc/video_feed_bloc.dart';
import '../widgets/video_feed_item.dart';

class VideoFeedPage extends StatefulWidget {
  final String? deepLinkVideoId;
  const VideoFeedPage({super.key, this.deepLinkVideoId});

  @override
  State<VideoFeedPage> createState() => _VideoFeedPageState();
}

class _VideoFeedPageState extends State<VideoFeedPage>
    with WidgetsBindingObserver {
  final PageController _pageController = PageController();
  final VideoPlayerManager _playerManager = VideoPlayerManager();
  int _currentIndex = 0;
  bool _isMuted = false;
  bool _firstVideoStarted = false;
  late VideoFeedBloc _bloc;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _bloc = getIt<VideoFeedBloc>()..add(LoadVideoFeedEvent());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _playerManager.pauseAll();
    } else if (state == AppLifecycleState.resumed) {
      _playerManager.resumeCurrent();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageController.dispose();
    _playerManager.disposeAll();
    _bloc.close();
    super.dispose();
  }

  /// Called once when video data first arrives.
  /// Immediately starts loading + playing video[0].
  void _startFirstVideo(List<String> urls) {
    if (_firstVideoStarted) return;
    _firstVideoStarted = true;

    _playerManager.getController(0, urls[0]).then((controller) {
      if (!mounted) return;
      if (controller != null) {
        _playerManager.onPageChanged(0, urls);
      }
      // Trigger rebuild so VideoFeedItem re-checks the manager
      setState(() {});
    });
  }

  void _toggleMute() {
    setState(() => _isMuted = !_isMuted);
    _playerManager.setVolume(_currentIndex, _isMuted ? 0 : 1);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: Scaffold(
        backgroundColor: Colors.black,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text(
            'ReelFlow',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: Icon(
                _isMuted ? Icons.volume_off : Icons.volume_up,
                color: Colors.white,
              ),
              onPressed: _toggleMute,
            ),
          ],
        ),
        body: BlocConsumer<VideoFeedBloc, VideoFeedState>(
          listener: (context, state) {
            if (state is VideoFeedLoaded) {
              final urls = state.videos.map((v) => v.url).toList();
              _startFirstVideo(urls);
            }
          },
          builder: (context, state) {
            // ── Loading ────────────────────────────────────────────
            if (state is VideoFeedInitial || state is VideoFeedLoading) {
              return const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Color(0xFFFF2D55)),
                    SizedBox(height: 16),
                    Text('Loading feed…',
                        style: TextStyle(color: Colors.white54, fontSize: 14)),
                  ],
                ),
              );
            }

            // ── Error ──────────────────────────────────────────────
            if (state is VideoFeedError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline,
                        color: Colors.white, size: 48),
                    const SizedBox(height: 16),
                    Text(state.message,
                        style: const TextStyle(color: Colors.white)),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF2D55),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        _firstVideoStarted = false;
                        context.read<VideoFeedBloc>().add(LoadVideoFeedEvent());
                      },
                    ),
                  ],
                ),
              );
            }

            // ── Loaded ─────────────────────────────────────────────
            if (state is VideoFeedLoaded) {
              final videos = state.videos;
              final urls = videos.map((v) => v.url).toList();

              return PageView.builder(
                controller: _pageController,
                scrollDirection: Axis.vertical,
                itemCount: videos.length,
                onPageChanged: (index) {
                  setState(() => _currentIndex = index);

                  // Ensure controller exists for this index
                  if (!_playerManager.isInitialized(index) &&
                      !_playerManager.isLoading(index)) {
                    _playerManager.getController(index, urls[index]).then((_) {
                      if (mounted) {
                        _playerManager.onPageChanged(index, urls);
                        setState(() {});
                      }
                    });
                  } else {
                    _playerManager.onPageChanged(index, urls);
                  }

                  // Load more near end
                  if (index >= videos.length - 2) {
                    context.read<VideoFeedBloc>().add(LoadMoreVideosEvent());
                  }
                },
                itemBuilder: (context, index) {
                  return VideoFeedItem(
                    key: ValueKey('feed_${videos[index].id}'),
                    video: videos[index],
                    playerManager: _playerManager,
                    index: index,
                    isMuted: _isMuted,
                    isActive: index == _currentIndex,
                    onLike: () => context
                        .read<VideoFeedBloc>()
                        .add(LikeVideoEvent(videos[index].id)),
                  );
                },
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}*/

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/player/video_player_manager.dart';
import '../../../bookmarks/presentation/bloc/bookmarks_bloc.dart';
import '../bloc/video_feed_bloc.dart';
import '../widgets/video_feed_item.dart';

class VideoFeedPage extends StatefulWidget {
  final String? deepLinkVideoId;
  const VideoFeedPage({super.key, this.deepLinkVideoId});

  @override
  State<VideoFeedPage> createState() => _VideoFeedPageState();
}

class _VideoFeedPageState extends State<VideoFeedPage>
    with WidgetsBindingObserver {
  final PageController _pageController = PageController();
  final VideoPlayerManager _playerManager = VideoPlayerManager();
  int _currentIndex = 0;
  bool _isMuted = false;
  bool _firstVideoStarted = false;
  late VideoFeedBloc _feedBloc;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _feedBloc = getIt<VideoFeedBloc>()..add(LoadVideoFeedEvent());

    // ✅ Load bookmarks so the Save button shows correct state immediately
    getIt<BookmarksBloc>().add(LoadBookmarksEvent());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _playerManager.pauseAll();
    } else if (state == AppLifecycleState.resumed) {
      _playerManager.resumeCurrent();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageController.dispose();
    _playerManager.disposeAll();
    _feedBloc.close();
    super.dispose();
  }

  void _startFirstVideo(List<String> urls) {
    if (_firstVideoStarted) return;
    _firstVideoStarted = true;
    _playerManager.getController(0, urls[0]).then((controller) {
      if (!mounted) return;
      if (controller != null) {
        _playerManager.onPageChanged(0, urls);
      }
      setState(() {});
    });
  }

  void _toggleMute() {
    setState(() => _isMuted = !_isMuted);
    _playerManager.setVolume(_currentIndex, _isMuted ? 0 : 1);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _feedBloc),
        // ✅ Provide the SINGLETON BookmarksBloc so VideoFeedItem can
        //    read/write bookmarks. Using .value so we don't close it here.
        BlocProvider.value(value: getIt<BookmarksBloc>()),
      ],
      child: Scaffold(
        backgroundColor: Colors.black,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text(
            'ReelFlow',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: Icon(
                _isMuted ? Icons.volume_off : Icons.volume_up,
                color: Colors.white,
              ),
              onPressed: _toggleMute,
            ),
          ],
        ),
        body: BlocConsumer<VideoFeedBloc, VideoFeedState>(
          listener: (context, state) {
            if (state is VideoFeedLoaded) {
              final urls = state.videos.map((v) => v.url).toList();
              _startFirstVideo(urls);
            }
          },
          builder: (context, state) {
            if (state is VideoFeedInitial || state is VideoFeedLoading) {
              return const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Color(0xFFFF2D55)),
                    SizedBox(height: 16),
                    Text('Loading feed…',
                        style: TextStyle(color: Colors.white54, fontSize: 14)),
                  ],
                ),
              );
            }

            if (state is VideoFeedError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline,
                        color: Colors.white, size: 48),
                    const SizedBox(height: 16),
                    Text(state.message,
                        style: const TextStyle(color: Colors.white)),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF2D55),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        _firstVideoStarted = false;
                        context.read<VideoFeedBloc>().add(LoadVideoFeedEvent());
                      },
                    ),
                  ],
                ),
              );
            }

            if (state is VideoFeedLoaded) {
              final videos = state.videos;
              final urls = videos.map((v) => v.url).toList();

              return PageView.builder(
                controller: _pageController,
                scrollDirection: Axis.vertical,
                itemCount: videos.length,
                onPageChanged: (index) {
                  setState(() => _currentIndex = index);
                  if (!_playerManager.isInitialized(index) &&
                      !_playerManager.isLoading(index)) {
                    _playerManager.getController(index, urls[index]).then((_) {
                      if (mounted) {
                        _playerManager.onPageChanged(index, urls);
                        setState(() {});
                      }
                    });
                  } else {
                    _playerManager.onPageChanged(index, urls);
                  }
                  if (index >= videos.length - 2) {
                    context.read<VideoFeedBloc>().add(LoadMoreVideosEvent());
                  }
                },
                itemBuilder: (context, index) {
                  return VideoFeedItem(
                    key: ValueKey('feed_${videos[index].id}'),
                    video: videos[index],
                    playerManager: _playerManager,
                    index: index,
                    isMuted: _isMuted,
                    isActive: index == _currentIndex,
                    onLike: () => context
                        .read<VideoFeedBloc>()
                        .add(LikeVideoEvent(videos[index].id)),
                  );
                },
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
