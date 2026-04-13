import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:video_player/video_player.dart';
import '../../../../core/di/injection.dart';
import '../bloc/hls_player_bloc.dart';

class HlsPlayerPage extends StatefulWidget {
  final String streamUrl;
  final String title;

  const HlsPlayerPage({
    super.key,
    required this.streamUrl,
    required this.title,
  });

  @override
  State<HlsPlayerPage> createState() => _HlsPlayerPageState();
}

class _HlsPlayerPageState extends State<HlsPlayerPage>
    with WidgetsBindingObserver {
  bool _showControls = true;
  Timer? _hideTimer;
  Timer? _tickTimer;
  late HlsPlayerBloc _bloc;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _bloc = getIt<HlsPlayerBloc>();
    _bloc.add(InitializeHlsPlayerEvent(
      url: widget.streamUrl,
      title: widget.title,
    ));
    _startTickTimer();
    _scheduleHideControls();
  }

  void _startTickTimer() {
    _tickTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      _bloc.add(PlayerTickEvent());
    });
  }

  void _scheduleHideControls() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _showControls = false);
    });
  }

  void _onTap() {
    setState(() => _showControls = !_showControls);
    if (_showControls) _scheduleHideControls();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _bloc.add(PlayPauseEvent());
    } else if (state == AppLifecycleState.resumed) {
      _bloc.add(PlayPauseEvent());
    }
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _tickTimer?.cancel();
    _bloc.add(DisposePlayerEvent());
    WidgetsBinding.instance.removeObserver(this);
    // Restore portrait after leaving
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: BlocBuilder<HlsPlayerBloc, HlsPlayerState>(
          builder: (context, state) {
            if (state is HlsPlayerLoading) {
              return const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Color(0xFFFF2D55)),
                    SizedBox(height: 16),
                    Text('Loading stream…',
                        style: TextStyle(color: Colors.white)),
                  ],
                ),
              );
            }

            if (state is HlsPlayerError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline,
                        color: Colors.red, size: 60),
                    const SizedBox(height: 12),
                    Text(state.message,
                        style: const TextStyle(color: Colors.white),
                        textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                      onPressed: () => _bloc.add(InitializeHlsPlayerEvent(
                        url: widget.streamUrl,
                        title: widget.title,
                      )),
                    ),
                  ],
                ),
              );
            }

            if (state is HlsPlayerPlaying) {
              return GestureDetector(
                onTap: _onTap,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Video player
                    Center(
                      child: AspectRatio(
                        aspectRatio: state.controller.value.aspectRatio,
                        child: VideoPlayer(state.controller),
                      ),
                    ),

                    // Buffering overlay
                    if (state.isBuffering)
                      const Center(
                        child:
                            CircularProgressIndicator(color: Color(0xFFFF2D55)),
                      ),

                    // Controls overlay
                    AnimatedOpacity(
                      opacity: _showControls ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 300),
                      child: IgnorePointer(
                        ignoring: !_showControls,
                        child: _buildControls(context, state),
                      ),
                    ),

                    // LIVE badge
                    if (state.isLive)
                      const Positioned(
                        top: 50,
                        left: 16,
                        child: _LiveBadge(),
                      ),
                  ],
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildControls(BuildContext context, HlsPlayerPlaying state) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.black54, Colors.transparent, Colors.black54],
          stops: [0, 0.5, 1],
        ),
      ),
      child: Column(
        children: [
          // Top bar
          SafeArea(
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                Expanded(
                  child: Text(
                    state.title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  icon: Icon(
                    state.isMuted ? Icons.volume_off : Icons.volume_up,
                    color: Colors.white,
                  ),
                  onPressed: () => context
                      .read<HlsPlayerBloc>()
                      .add(SetVolumeEvent(state.isMuted ? 1.0 : 0.0)),
                ),
              ],
            ),
          ),

          const Spacer(),

          // Center play/pause
          Center(
            child: GestureDetector(
              onTap: () => context.read<HlsPlayerBloc>().add(PlayPauseEvent()),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Colors.black45,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  state.isPlaying ? Icons.pause : Icons.play_arrow,
                  color: Colors.white,
                  size: 48,
                ),
              ),
            ),
          ),

          const Spacer(),

          // Bottom seek bar
          if (!state.isLive)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _BufferedSeekBar(state: state),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _formatDuration(state.position),
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 12),
                      ),
                      Text(
                        _formatDuration(state.duration),
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _BufferedSeekBar extends StatelessWidget {
  final HlsPlayerPlaying state;
  const _BufferedSeekBar({required this.state});

  @override
  Widget build(BuildContext context) {
    final duration = state.duration.inMilliseconds.toDouble();
    if (duration == 0) return const SizedBox.shrink();
    final position =
        state.position.inMilliseconds.toDouble().clamp(0.0, duration);
    final bufferedEnd = state.buffered.isNotEmpty
        ? state.buffered.last.end.inMilliseconds.toDouble().clamp(0.0, duration)
        : 0.0;

    return Stack(
      children: [
        // Buffered progress
        LinearProgressIndicator(
          value: bufferedEnd / duration,
          backgroundColor: Colors.white24,
          valueColor: const AlwaysStoppedAnimation(Colors.white38),
          minHeight: 4,
        ),
        // Playback progress
        Slider(
          value: position,
          min: 0,
          max: duration,
          activeColor: const Color(0xFFFF2D55),
          inactiveColor: Colors.transparent,
          onChanged: (v) => context
              .read<HlsPlayerBloc>()
              .add(SeekEvent(Duration(milliseconds: v.toInt()))),
        ),
      ],
    );
  }
}

class _LiveBadge extends StatelessWidget {
  const _LiveBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, color: Colors.white, size: 8),
          SizedBox(width: 4),
          Text('LIVE',
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12)),
        ],
      ),
    );
  }
}
