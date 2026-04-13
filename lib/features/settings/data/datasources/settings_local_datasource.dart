import 'dart:convert';
import 'package:hive/hive.dart';
import '../../domain/entities/app_settings.dart';

abstract class SettingsLocalDataSource {
  Future<AppSettings> getSettings();
  Future<void> saveSettings(AppSettings settings);
  Future<String> getCacheSize();
  Future<void> clearCache();
}

class SettingsLocalDataSourceImpl implements SettingsLocalDataSource {
  final Box box;
  SettingsLocalDataSourceImpl(this.box);

  @override
  Future<AppSettings> getSettings() async {
    final raw = box.get('settings') as String?;
    if (raw == null) return const AppSettings();
    return AppSettings.fromJson(Map<String, dynamic>.from(jsonDecode(raw)));
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    await box.put('settings', jsonEncode(settings.toJson()));
  }

  @override
  Future<String> getCacheSize() async {
    // Mock cache size — real implementation would query path_provider dirs
    await Future.delayed(const Duration(milliseconds: 100));
    return '47.3 MB';
  }

  @override
  Future<void> clearCache() async {
    await Future.delayed(const Duration(milliseconds: 500));
    // In production: delete cached_network_image cache + video cache dirs
  }
}
