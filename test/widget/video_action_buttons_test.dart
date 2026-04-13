import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reel_flow/features/video_feed/domain/entities/video_item.dart';
import 'package:reel_flow/features/video_feed/presentation/widgets/video_action_buttons.dart';

// ─── Shared test fixtures ─────────────────────────────────────────────────────

const tVideo = VideoItem(
  id: 'v1',
  url: 'https://example.com/video.m3u8',
  thumbnail: 'https://example.com/thumb.jpg',
  username: '@testuser',
  caption: 'Test caption',
  likes: 1234,
  comments: 56,
  shares: 12,
  isLiked: false,
);

const tLikedVideo = VideoItem(
  id: 'v2',
  url: 'https://example.com/video.m3u8',
  thumbnail: 'https://example.com/thumb.jpg',
  username: '@testuser',
  caption: 'Test',
  likes: 100,
  comments: 10,
  shares: 5,
  isLiked: true,
);

/// Helper: pumps [VideoActionButtons] with all required params.
/// [isBookmarked] defaults to false; [onSave] defaults to no-op.
Future<void> pumpButtons(
  WidgetTester tester, {
  VideoItem video = tVideo,
  VoidCallback? onLike,
  VoidCallback? onSave,
  bool isBookmarked = false,
  String Function(int)? formatCount,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: VideoActionButtons(
          video: video,
          onLike: onLike ?? () {},
          onSave: onSave ?? () {},
          isBookmarked: isBookmarked,
          formatCount: formatCount ?? (n) => '$n',
        ),
      ),
    ),
  );
}

// ─── Tests ────────────────────────────────────────────────────────────────────

void main() {
  // ── Like button ─────────────────────────────────────────────────────────────

  group('Like button', () {
    testWidgets('shows formatted like count', (tester) async {
      await pumpButtons(
        tester,
        formatCount: (n) =>
            n >= 1000 ? '${(n / 1000).toStringAsFixed(1)}K' : '$n',
      );

      // 1234 → '1.2K'
      expect(find.text('1.2K'), findsOneWidget);
    });

    testWidgets('shows outline heart icon when not liked', (tester) async {
      await pumpButtons(tester, video: tVideo);

      expect(find.byIcon(Icons.favorite_border), findsOneWidget);
      expect(find.byIcon(Icons.favorite), findsNothing);
    });

    testWidgets('shows filled heart icon when liked', (tester) async {
      await pumpButtons(tester, video: tLikedVideo);

      expect(find.byIcon(Icons.favorite), findsOneWidget);
      expect(find.byIcon(Icons.favorite_border), findsNothing);
    });

    testWidgets('triggers onLike callback when tapped', (tester) async {
      var liked = false;
      await pumpButtons(tester, onLike: () => liked = true);

      await tester.tap(find.byIcon(Icons.favorite_border));
      await tester.pump();

      expect(liked, isTrue);
    });

    testWidgets('does not trigger onLike when tapping other buttons',
        (tester) async {
      var likeCount = 0;
      await pumpButtons(tester, onLike: () => likeCount++);

      // Tap comment button instead
      await tester.tap(find.byIcon(Icons.comment_outlined));
      await tester.pump();

      expect(likeCount, 0);
    });
  });

  // ── Save / Bookmark button ───────────────────────────────────────────────────

  group('Save button', () {
    testWidgets('shows outline bookmark icon when NOT bookmarked',
        (tester) async {
      await pumpButtons(tester, isBookmarked: false);

      expect(find.byIcon(Icons.bookmark_border), findsOneWidget);
      expect(find.byIcon(Icons.bookmark), findsNothing);
    });

    testWidgets('shows filled bookmark icon when bookmarked', (tester) async {
      await pumpButtons(tester, isBookmarked: true);

      expect(find.byIcon(Icons.bookmark), findsOneWidget);
      expect(find.byIcon(Icons.bookmark_border), findsNothing);
    });

    testWidgets('shows "Save" label when not bookmarked', (tester) async {
      await pumpButtons(tester, isBookmarked: false);

      expect(find.text('Save'), findsOneWidget);
      expect(find.text('Saved'), findsNothing);
    });

    testWidgets('shows "Saved" label when bookmarked', (tester) async {
      await pumpButtons(tester, isBookmarked: true);

      expect(find.text('Saved'), findsOneWidget);
      expect(find.text('Save'), findsNothing);
    });

    testWidgets('triggers onSave callback when tapped', (tester) async {
      var saved = false;
      await pumpButtons(tester, onSave: () => saved = true);

      await tester.tap(find.byIcon(Icons.bookmark_border));
      await tester.pump();

      expect(saved, isTrue);
    });

    testWidgets('triggers onSave when tapping filled bookmark', (tester) async {
      var saved = false;
      await pumpButtons(
        tester,
        isBookmarked: true,
        onSave: () => saved = true,
      );

      await tester.tap(find.byIcon(Icons.bookmark));
      await tester.pump();

      expect(saved, isTrue);
    });

    testWidgets('does not trigger onSave when tapping like button',
        (tester) async {
      var saveCount = 0;
      await pumpButtons(tester, onSave: () => saveCount++);

      await tester.tap(find.byIcon(Icons.favorite_border));
      await tester.pump();

      expect(saveCount, 0);
    });
  });

  // ── Comment & Share buttons ──────────────────────────────────────────────────

  group('Comment and Share buttons', () {
    testWidgets('shows comment icon and count', (tester) async {
      await pumpButtons(
        tester,
        formatCount: (n) => '$n',
      );

      expect(find.byIcon(Icons.comment_outlined), findsOneWidget);
      expect(find.text('56'), findsOneWidget); // tVideo.comments = 56
    });

    testWidgets('shows share icon and count', (tester) async {
      await pumpButtons(
        tester,
        formatCount: (n) => '$n',
      );

      expect(find.byIcon(Icons.share_outlined), findsOneWidget);
      expect(find.text('12'), findsOneWidget); // tVideo.shares = 12
    });
  });

  // ── Layout ───────────────────────────────────────────────────────────────────

  group('Layout', () {
    testWidgets('renders all 4 action buttons', (tester) async {
      await pumpButtons(tester);

      // Each button has an icon
      expect(find.byType(Icon), findsNWidgets(4));
    });

    testWidgets('renders without overflow on small screen', (tester) async {
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await pumpButtons(tester);
      // No RenderFlex overflow exceptions should be thrown
    });
  });
}
