import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

enum VideoQuality { auto, q360p, q720p, q1080p }

class AppSettings extends Equatable {
  final ThemeMode themeMode;
  final VideoQuality defaultQuality;
  final bool autoPlayOnWifiOnly;
  final bool dataSaverMode;

  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.defaultQuality = VideoQuality.auto,
    this.autoPlayOnWifiOnly = false,
    this.dataSaverMode = false,
  });

  AppSettings copyWith({
    ThemeMode? themeMode,
    VideoQuality? defaultQuality,
    bool? autoPlayOnWifiOnly,
    bool? dataSaverMode,
  }) =>
      AppSettings(
        themeMode: themeMode ?? this.themeMode,
        defaultQuality: defaultQuality ?? this.defaultQuality,
        autoPlayOnWifiOnly: autoPlayOnWifiOnly ?? this.autoPlayOnWifiOnly,
        dataSaverMode: dataSaverMode ?? this.dataSaverMode,
      );

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode.index,
        'defaultQuality': defaultQuality.index,
        'autoPlayOnWifiOnly': autoPlayOnWifiOnly,
        'dataSaverMode': dataSaverMode,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        themeMode: ThemeMode.values[json['themeMode'] as int? ?? 0],
        defaultQuality:
            VideoQuality.values[json['defaultQuality'] as int? ?? 0],
        autoPlayOnWifiOnly: json['autoPlayOnWifiOnly'] as bool? ?? false,
        dataSaverMode: json['dataSaverMode'] as bool? ?? false,
      );

  @override
  List<Object?> get props =>
      [themeMode, defaultQuality, autoPlayOnWifiOnly, dataSaverMode];
}
