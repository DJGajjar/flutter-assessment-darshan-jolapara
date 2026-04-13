import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../../../core/di/injection.dart';
import '../../domain/entities/app_settings.dart';
import '../bloc/settings_bloc.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String _cacheSize = '…';
  String _appVersion = '…';
  String _deviceModel = '…';
  bool _clearingCache = false;

  @override
  void initState() {
    super.initState();
    _loadDeviceInfo();
  }

  Future<void> _loadDeviceInfo() async {
    final pkgInfo = await PackageInfo.fromPlatform();
    final deviceInfo = DeviceInfoPlugin();
    String model = 'Unknown';
    try {
      final android = await deviceInfo.androidInfo;
      model = '${android.manufacturer} ${android.model}';
    } catch (_) {
      try {
        final ios = await deviceInfo.iosInfo;
        model = ios.utsname.machine;
      } catch (_) {}
    }
    if (mounted) {
      setState(() {
        _appVersion = '${pkgInfo.version} (${pkgInfo.buildNumber})';
        _deviceModel = model;
        _cacheSize = '47.3 MB'; // mock
      });
    }
  }

  Future<void> _clearCache() async {
    setState(() => _clearingCache = true);
    await Future.delayed(const Duration(milliseconds: 800));
    if (mounted) {
      setState(() {
        _clearingCache = false;
        _cacheSize = '0 B';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cache cleared successfully')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<SettingsBloc>()..add(LoadSettingsEvent()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Settings',
              style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        body: BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, state) {
            if (state is! SettingsLoaded) {
              return const Center(child: CircularProgressIndicator());
            }
            final s = state.settings;
            return ListView(
              children: [
                // --- Appearance ---
                _SectionHeader('Appearance'),
                _SettingsTile(
                  icon: Icons.palette_outlined,
                  title: 'Theme',
                  subtitle: _themeName(s.themeMode),
                  trailing: DropdownButton<ThemeMode>(
                    value: s.themeMode,
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(
                          value: ThemeMode.system, child: Text('System')),
                      DropdownMenuItem(
                          value: ThemeMode.light, child: Text('Light')),
                      DropdownMenuItem(
                          value: ThemeMode.dark, child: Text('Dark')),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        context.read<SettingsBloc>().add(UpdateThemeEvent(v));
                      }
                    },
                  ),
                ),

                // --- Playback ---
                _SectionHeader('Playback'),
                _SettingsTile(
                  icon: Icons.hd_outlined,
                  title: 'Default Video Quality',
                  subtitle: _qualityName(s.defaultQuality),
                  trailing: DropdownButton<VideoQuality>(
                    value: s.defaultQuality,
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(
                          value: VideoQuality.auto, child: Text('Auto')),
                      DropdownMenuItem(
                          value: VideoQuality.q360p, child: Text('360p')),
                      DropdownMenuItem(
                          value: VideoQuality.q720p, child: Text('720p')),
                      DropdownMenuItem(
                          value: VideoQuality.q1080p, child: Text('1080p')),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        context.read<SettingsBloc>().add(UpdateQualityEvent(v));
                      }
                    },
                  ),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.wifi),
                  title: const Text('Auto-play on Wi-Fi only'),
                  subtitle: const Text('Saves mobile data'),
                  value: s.autoPlayOnWifiOnly,
                  onChanged: (v) => context
                      .read<SettingsBloc>()
                      .add(UpdateAutoPlayWifiEvent(v)),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.data_saver_on_outlined),
                  title: const Text('Data Saver Mode'),
                  subtitle:
                      const Text('Load thumbnails instead of auto-playing'),
                  value: s.dataSaverMode,
                  onChanged: (v) =>
                      context.read<SettingsBloc>().add(UpdateDataSaverEvent(v)),
                ),

                // --- Storage ---
                _SectionHeader('Storage'),
                _SettingsTile(
                  icon: Icons.storage_outlined,
                  title: 'Cache Size',
                  subtitle: _cacheSize,
                  trailing: _clearingCache
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : TextButton(
                          onPressed: _clearCache,
                          child: const Text('Clear'),
                        ),
                ),

                // --- HLS Streams ---
                _SectionHeader('Test HLS Streams'),
                _HlsStreamTile(
                  title: 'Apple Bipbop (Multi-bitrate)',
                  url:
                      'https://devstreaming-cdn.apple.com/videos/streaming/examples/bipbop_4x3/bipbop_4x3.m3u8',
                ),
                _HlsStreamTile(
                  title: 'Unified Streaming (Live)',
                  url:
                      'https://demo.unified-streaming.com/k8s/live/hls/scte35.m3u8',
                ),

                // --- About ---
                _SectionHeader('About'),
                _SettingsTile(
                  icon: Icons.info_outline,
                  title: 'App Version',
                  subtitle: _appVersion,
                ),
                _SettingsTile(
                  icon: Icons.phone_android,
                  title: 'Device',
                  subtitle: _deviceModel,
                ),
                const SizedBox(height: 32),
              ],
            );
          },
        ),
      ),
    );
  }

  String _themeName(ThemeMode m) => switch (m) {
        ThemeMode.system => 'System',
        ThemeMode.light => 'Light',
        ThemeMode.dark => 'Dark',
      };

  String _qualityName(VideoQuality q) => switch (q) {
        VideoQuality.auto => 'Auto',
        VideoQuality.q360p => '360p',
        VideoQuality.q720p => '720p',
        VideoQuality.q1080p => '1080p',
      };
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: trailing,
    );
  }
}

class _HlsStreamTile extends StatelessWidget {
  final String title;
  final String url;
  const _HlsStreamTile({required this.title, required this.url});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.live_tv_outlined),
      title: Text(title, style: const TextStyle(fontSize: 14)),
      trailing: const Icon(Icons.play_arrow, color: Color(0xFFFF2D55)),
      onTap: () {
        // ✅ Use GoRouter — Navigator.pushNamed doesn't work with GoRouter
        final encodedUrl = Uri.encodeComponent(url);
        final encodedTitle = Uri.encodeComponent(title);
        context.go('/hls?url=$encodedUrl&title=$encodedTitle');
      },
    );
  }
}
