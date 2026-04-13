/*import 'package:video_player/video_player.dart';

/// Manages VideoPlayerController lifecycle to prevent memory leaks.
/// Pre-loads the next video while current is playing.
class VideoPlayerManager {
  final Map<int, VideoPlayerController> _controllers = {};
  int? _currentIndex;

  Future<VideoPlayerController> getController(int index, String url) async {
    if (_controllers.containsKey(index)) {
      return _controllers[index]!;
    }

    final controller = url.endsWith('.m3u8')
        ? VideoPlayerController.networkUrl(
            Uri.parse(url),
            httpHeaders: {'Accept': 'application/x-mpegURL'},
            videoPlayerOptions: VideoPlayerOptions(mixWithOthers: false),
          )
        : VideoPlayerController.networkUrl(
            Uri.parse(url),
            videoPlayerOptions: VideoPlayerOptions(mixWithOthers: false),
          );

    _controllers[index] = controller;
    await controller.initialize();
    controller.setLooping(true);
    return controller;
  }

  Future<void> setCurrentIndex(int index, List<String> urls) async {
    final prev = _currentIndex;
    _currentIndex = index;

    // Pause and dispose controllers far from current
    final toDispose = _controllers.keys
        .where((k) => (k - index).abs() > 2)
        .toList();
    for (final k in toDispose) {
      await _controllers[k]?.dispose();
      _controllers.remove(k);
    }

    // Pause previously playing video
    if (prev != null && prev != index) {
      _controllers[prev]?.pause();
    }

    // Play current
    _controllers[index]?.play();

    // Pre-load next video
    if (index + 1 < urls.length) {
      getController(index + 1, urls[index + 1]);
    }
  }

  void pauseAll() {
    for (final c in _controllers.values) {
      c.pause();
    }
  }

  void resumeCurrent() {
    if (_currentIndex != null) {
      _controllers[_currentIndex!]?.play();
    }
  }

  Future<void> disposeAll() async {
    for (final c in _controllers.values) {
      await c.dispose();
    }
    _controllers.clear();
    _currentIndex = null;
  }

  VideoPlayerController? operator [](int index) => _controllers[index];
}*/

import 'package:flutter/foundation.dart';
import 'package:video_player/video_player.dart';

enum _ControllerStatus { loading, ready, failed }

class VideoPlayerManager {
  final Map<int, VideoPlayerController> _controllers = {};
  final Map<int, _ControllerStatus> _status = {};
  int? _currentIndex;

  bool isInitialized(int index) => _status[index] == _ControllerStatus.ready;
  bool isLoading(int index) => _status[index] == _ControllerStatus.loading;
  bool isFailed(int index) => _status[index] == _ControllerStatus.failed;

  VideoPlayerController? operator [](int index) => _controllers[index];

  /// Initialize a controller for [index] at [url].
  /// Returns the controller on success, null on failure.
  Future<VideoPlayerController?> getController(int index, String url) async {
    // Already ready
    if (_status[index] == _ControllerStatus.ready &&
        _controllers.containsKey(index)) {
      return _controllers[index]!;
    }

    // Already loading — wait up to 20s
    if (_status[index] == _ControllerStatus.loading) {
      for (int i = 0; i < 80; i++) {
        await Future.delayed(const Duration(milliseconds: 250));
        if (_status[index] == _ControllerStatus.ready) {
          return _controllers[index];
        }
        if (_status[index] == _ControllerStatus.failed) return null;
      }
      return null;
    }

    // Dispose old controller at this slot
    await _disposeAt(index);

    _status[index] = _ControllerStatus.loading;

    final controller = VideoPlayerController.networkUrl(
      Uri.parse(url),
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: false),
    );
    _controllers[index] = controller;

    try {
      debugPrint('📹 Initializing video [$index]: $url');

      await controller.initialize().timeout(
            const Duration(seconds: 20),
            onTimeout: () => throw Exception('Init timeout after 20s'),
          );

      controller.setLooping(true);
      _status[index] = _ControllerStatus.ready;
      debugPrint('✅ Video ready [$index]');
      return controller;
    } catch (e) {
      debugPrint('❌ Video failed [$index]: $e');
      _status[index] = _ControllerStatus.failed;
      await controller.dispose();
      _controllers.remove(index);
      return null;
    }
  }

  /// Called on every page change.
  Future<void> onPageChanged(int index, List<String> urls) async {
    final prev = _currentIndex;
    _currentIndex = index;

    // Pause previous
    if (prev != null && prev != index) {
      _controllers[prev]?.pause();
    }

    // Play current if ready
    if (_status[index] == _ControllerStatus.ready) {
      await _controllers[index]!.setVolume(1.0);
      await _controllers[index]!.play();
    }

    // Pre-load next
    if (index + 1 < urls.length &&
        _status[index + 1] != _ControllerStatus.ready &&
        _status[index + 1] != _ControllerStatus.loading) {
      getController(index + 1, urls[index + 1]);
    }

    // Dispose far-away (> 3 slots)
    final toDispose =
        _controllers.keys.where((k) => (k - index).abs() > 3).toList();
    for (final k in toDispose) {
      await _disposeAt(k);
    }
  }

  Future<void> _disposeAt(int index) async {
    if (_controllers.containsKey(index)) {
      await _controllers[index]!.dispose();
      _controllers.remove(index);
    }
    _status.remove(index);
  }

  void pauseAll() {
    for (final c in _controllers.values) {
      c.pause();
    }
  }

  void resumeCurrent() {
    if (_currentIndex != null &&
        _status[_currentIndex!] == _ControllerStatus.ready) {
      _controllers[_currentIndex!]?.play();
    }
  }

  void setVolume(int index, double volume) {
    if (_status[index] == _ControllerStatus.ready) {
      _controllers[index]?.setVolume(volume);
    }
  }

  Future<void> disposeAll() async {
    final keys = List<int>.from(_controllers.keys);
    for (final k in keys) {
      await _disposeAt(k);
    }
    _currentIndex = null;
  }
}
