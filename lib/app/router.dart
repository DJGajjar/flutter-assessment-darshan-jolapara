import 'package:go_router/go_router.dart';
import '../features/video_feed/presentation/pages/video_feed_page.dart';
import '../features/hls_player/presentation/pages/hls_player_page.dart';
import '../features/image_gallery/presentation/pages/image_feed_page.dart';
import '../features/image_gallery/presentation/pages/gallery_viewer_page.dart';
import '../features/explore/presentation/pages/explore_page.dart';
import '../features/bookmarks/presentation/pages/bookmarks_page.dart';
import '../features/settings/presentation/pages/settings_page.dart';
import 'shell_scaffold.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/feed',
    debugLogDiagnostics: true,
    routes: [
      ShellRoute(
        builder: (context, state, child) => ShellScaffold(child: child),
        routes: [
          GoRoute(
            path: '/feed',
            name: 'feed',
            builder: (context, state) => const VideoFeedPage(),
          ),
          GoRoute(
            path: '/gallery',
            name: 'gallery',
            builder: (context, state) => const ImageFeedPage(),
            routes: [
              GoRoute(
                path: 'viewer',
                name: 'gallery-viewer',
                builder: (context, state) {
                  final extra = state.extra as Map<String, dynamic>;
                  return GalleryViewerPage(
                    images: extra['images'] as List<String>,
                    initialIndex: extra['index'] as int,
                  );
                },
              ),
            ],
          ),
          GoRoute(
            path: '/explore',
            name: 'explore',
            builder: (context, state) => const ExplorePage(),
          ),
          GoRoute(
            path: '/bookmarks',
            name: 'bookmarks',
            builder: (context, state) => const BookmarksPage(),
          ),
          GoRoute(
            path: '/settings',
            name: 'settings',
            builder: (context, state) => const SettingsPage(),
          ),
        ],
      ),
      // Deep link route for HLS Player (outside shell)
      GoRoute(
        path: '/hls',
        name: 'hls',
        builder: (context, state) {
          final url = state.uri.queryParameters['url'] ??
              'https://devstreaming-cdn.apple.com/videos/streaming/examples/bipbop_4x3/bipbop_4x3.m3u8';
          final title = state.uri.queryParameters['title'] ?? 'HLS Stream';
          return HlsPlayerPage(streamUrl: url, title: title);
        },
      ),
      // Deep link: reelflow://video/:id
      GoRoute(
        path: '/video/:id',
        name: 'video-deep',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return VideoFeedPage(deepLinkVideoId: id);
        },
      ),
    ],
  );
}
