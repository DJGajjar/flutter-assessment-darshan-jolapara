import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:video_player/video_player.dart';
import '../../../../core/player/video_player_manager.dart';
import '../../../bookmarks/domain/entities/bookmark_item.dart';
import '../../../bookmarks/presentation/bloc/bookmarks_bloc.dart';
import '../../domain/entities/video_item.dart';
import 'heart_burst_animation.dart';
import 'video_action_buttons.dart';

class VideoFeedItem extends StatefulWidget {
  final VideoItem video;
  final VideoPlayerManager playerManager;
  final int index;
  final bool isMuted;
  final bool isActive;
  final VoidCallback onLike;

  const VideoFeedItem({
    super.key,
    required this.video,
    required this.playerManager,
    required this.index,
    required this.isMuted,
    required this.isActive,
    required this.onLike,
  });

  @override
  State<VideoFeedItem> createState() => _VideoFeedItemState();
}

class _VideoFeedItemState extends State<VideoFeedItem> {
  VideoPlayerController? _controller;
  bool _initialized = false;
  bool _failed = false;
  Timer? _pollTimer;

  bool _showHeart = false;
  Offset _heartPosition = Offset.zero;

  @override
  void initState() {
    super.initState();
    _startPolling();
  }

  void _startPolling() {
    _checkManager();
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(milliseconds: 300), (_) {
      if (!mounted) {
        _pollTimer?.cancel();
        return;
      }
      _checkManager();
    });
  }

  void _checkManager() {
    final isReady = widget.playerManager.isInitialized(widget.index);
    final hasFailed = widget.playerManager.isFailed(widget.index);
    final c = widget.playerManager[widget.index];

    if (isReady && c != null) {
      _pollTimer?.cancel();
      _attachController(c);
    } else if (hasFailed) {
      _pollTimer?.cancel();
      if (mounted) setState(() => _failed = true);
    }
  }

  void _attachController(VideoPlayerController c) {
    if (!mounted) return;
    _controller?.removeListener(_onUpdate);
    _controller = c;
    _controller!.addListener(_onUpdate);
    setState(() {
      _initialized = c.value.isInitialized;
      _failed = false;
    });
    if (widget.isActive && _initialized) {
      _controller!.setVolume(widget.isMuted ? 0 : 1);
      _controller!.play();
    }
  }

  void _onUpdate() {
    if (!mounted) return;
    final init = _controller?.value.isInitialized ?? false;
    if (init != _initialized) setState(() => _initialized = init);
  }

  @override
  void didUpdateWidget(VideoFeedItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isMuted != oldWidget.isMuted && _initialized) {
      _controller?.setVolume(widget.isMuted ? 0 : 1);
    }
    if (widget.isActive != oldWidget.isActive) {
      if (widget.isActive) {
        final c = widget.playerManager[widget.index];
        if (c != null && c != _controller) {
          _attachController(c);
        } else if (_initialized) {
          _controller?.setVolume(widget.isMuted ? 0 : 1);
          _controller?.play();
        } else if (!_failed) {
          _startPolling();
        }
      } else {
        _controller?.pause();
      }
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _controller?.removeListener(_onUpdate);
    super.dispose();
  }

  void _onDoubleTap(TapDownDetails details) {
    widget.onLike();
    setState(() {
      _showHeart = true;
      _heartPosition = details.localPosition;
    });
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _showHeart = false);
    });
  }

  /// Save/unsave the current video.
  ///
  /// FIX: Read bloc state BEFORE dispatching the event so the snackbar
  /// message is correct. Previously bloc was read twice — once to dispatch,
  /// once to check state — but the state had already changed by the second
  /// read, giving wrong snackbar text and causing unnecessary rebuilds that
  /// paused the video.
  void _onSave(BuildContext context) {
    final bloc = context.read<BookmarksBloc>();

    // Check current saved state BEFORE toggling
    final isCurrentlySaved = bloc.state is BookmarksLoaded &&
        (bloc.state as BookmarksLoaded)
            .items
            .any((i) => i.mediaId == widget.video.id);

    // Build bookmark using the SAME stable thumbnail from VideoItem
    final bookmark = BookmarkItem(
      id: 'bm_${widget.video.id}',
      mediaId: widget.video.id,
      type: BookmarkType.video,
      thumbnailUrl: widget.video.thumbnail, // stable picsum /id/N/ URL
      title: widget.video.username,
      savedAt: DateTime.now(),
    );

    // Dispatch toggle AFTER reading current state
    bloc.add(ToggleBookmarkEvent(bookmark));

    // Show snackbar based on state we read BEFORE the toggle
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isCurrentlySaved ? 'Removed from Saved' : 'Added to Saved ✓',
          style: const TextStyle(color: Colors.white),
        ),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFFFF2D55),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 80),
      ),
    );
  }

  String _fmt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return '$n';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTapDown: _onDoubleTap,
      onDoubleTap: () {},
      child: Stack(
        fit: StackFit.expand,
        children: [
          // ── Video / Thumbnail ──────────────────────────────────
          _buildBackground(),

          // ── Bottom gradient ────────────────────────────────────
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 320,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Colors.black87, Colors.transparent],
                ),
              ),
            ),
          ),

          // ── Buffering spinner ──────────────────────────────────
          if (_initialized && (_controller?.value.isBuffering ?? false))
            const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFFF2D55),
                strokeWidth: 2.5,
              ),
            ),

          // ── Heart burst ────────────────────────────────────────
          if (_showHeart)
            Positioned(
              left: _heartPosition.dx - 50,
              top: _heartPosition.dy - 50,
              child: const HeartBurstAnimation(),
            ),

          // ── Username + Caption ─────────────────────────────────
          Positioned(
            left: 16,
            right: 80,
            bottom: 100,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.video.username,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.video.caption,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          // ── Action Buttons ─────────────────────────────────────
          Positioned(
            right: 12,
            bottom: 100,
            // BlocBuilder scoped ONLY to action buttons — does NOT rebuild
            // the video player, preventing accidental pause on save.
            child: BlocBuilder<BookmarksBloc, BookmarksState>(
              buildWhen: (prev, curr) {
                // Only rebuild when the saved status of THIS video changes
                if (curr is! BookmarksLoaded) return false;
                if (prev is! BookmarksLoaded) return true;
                final wasBookmarked =
                    prev.items.any((i) => i.mediaId == widget.video.id);
                final isBookmarked =
                    curr.items.any((i) => i.mediaId == widget.video.id);
                return wasBookmarked != isBookmarked;
              },
              builder: (context, bookmarkState) {
                final isBookmarked = bookmarkState is BookmarksLoaded &&
                    bookmarkState.items
                        .any((i) => i.mediaId == widget.video.id);
                return VideoActionButtons(
                  video: widget.video,
                  onLike: widget.onLike,
                  onSave: () => _onSave(context),
                  isBookmarked: isBookmarked,
                  formatCount: _fmt,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    // ✅ Video playing
    if (_initialized && _controller != null) {
      return SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: _controller!.value.size.width,
            height: _controller!.value.size.height,
            child: VideoPlayer(_controller!),
          ),
        ),
      );
    }

    // ❌ Failed — show thumbnail + retry
    if (_failed) {
      return Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            widget.video.thumbnail,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                const ColoredBox(color: Colors.black54),
          ),
          const ColoredBox(color: Colors.black54),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.wifi_off, color: Colors.white70, size: 36),
                const SizedBox(height: 8),
                const Text(
                  'Could not load video',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  icon:
                      const Icon(Icons.refresh, color: Colors.white, size: 16),
                  label: const Text('Retry',
                      style: TextStyle(color: Colors.white)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.white54),
                  ),
                  onPressed: () {
                    setState(() => _failed = false);
                    widget.playerManager
                        .getController(widget.index, widget.video.url)
                        .then((_) {
                      if (mounted) _startPolling();
                    });
                  },
                ),
              ],
            ),
          ),
        ],
      );
    }

    // ⏳ Loading — thumbnail + spinner (only on active item)
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.network(
          widget.video.thumbnail,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const ColoredBox(color: Colors.black54),
        ),
        if (widget.isActive)
          const ColoredBox(
            color: Colors.black38,
            child: Center(
              child: CircularProgressIndicator(
                color: Color(0xFFFF2D55),
                strokeWidth: 3,
              ),
            ),
          ),
      ],
    );
  }
}
