/*import 'package:flutter/material.dart';
import '../../domain/entities/video_item.dart';

class VideoActionButtons extends StatelessWidget {
  final VideoItem video;
  final VoidCallback onLike;
  final String Function(int) formatCount;

  const VideoActionButtons({
    super.key,
    required this.video,
    required this.onLike,
    required this.formatCount,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ActionButton(
          icon: video.isLiked ? Icons.favorite : Icons.favorite_border,
          iconColor: video.isLiked ? Colors.red : Colors.white,
          label: formatCount(video.likes),
          onTap: onLike,
        ),
        const SizedBox(height: 20),
        _ActionButton(
          icon: Icons.comment_outlined,
          label: formatCount(video.comments),
          onTap: () {},
        ),
        const SizedBox(height: 20),
        _ActionButton(
          icon: Icons.share_outlined,
          label: formatCount(video.shares),
          onTap: () {},
        ),
        const SizedBox(height: 20),
        // Bookmark
        _ActionButton(
          icon: Icons.bookmark_border,
          label: 'Save',
          onTap: () {},
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    this.iconColor = Colors.white,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 32),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}*/

import 'package:flutter/material.dart';
import '../../domain/entities/video_item.dart';

class VideoActionButtons extends StatelessWidget {
  final VideoItem video;
  final VoidCallback onLike;
  final VoidCallback onSave; // ✅ NEW: triggered when Save tapped
  final bool isBookmarked; // ✅ NEW: shows filled/outline bookmark icon
  final String Function(int) formatCount;

  const VideoActionButtons({
    super.key,
    required this.video,
    required this.onLike,
    required this.onSave,
    required this.isBookmarked,
    required this.formatCount,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Like
        _ActionButton(
          icon: video.isLiked ? Icons.favorite : Icons.favorite_border,
          iconColor: video.isLiked ? Colors.red : Colors.white,
          label: formatCount(video.likes),
          onTap: onLike,
        ),
        const SizedBox(height: 20),
        // Comment
        _ActionButton(
          icon: Icons.comment_outlined,
          label: formatCount(video.comments),
          onTap: () {},
        ),
        const SizedBox(height: 20),
        // Share
        _ActionButton(
          icon: Icons.share_outlined,
          label: formatCount(video.shares),
          onTap: () {},
        ),
        const SizedBox(height: 20),
        // ✅ Save/Bookmark — now functional
        _ActionButton(
          icon: isBookmarked ? Icons.bookmark : Icons.bookmark_border,
          iconColor: isBookmarked ? const Color(0xFFFF2D55) : Colors.white,
          label: isBookmarked ? 'Saved' : 'Save',
          onTap: onSave,
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    this.iconColor = Colors.white,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 32),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
