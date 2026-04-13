part of 'settings_bloc.dart';

// --- Events ---
abstract class SettingsEvent extends Equatable {
  const SettingsEvent();
  @override
  List<Object?> get props => [];
}

class LoadSettingsEvent extends SettingsEvent {}

class UpdateThemeEvent extends SettingsEvent {
  final ThemeMode themeMode;
  const UpdateThemeEvent(this.themeMode);
  @override
  List<Object?> get props => [themeMode];
}

class UpdateQualityEvent extends SettingsEvent {
  final VideoQuality quality;
  const UpdateQualityEvent(this.quality);
  @override
  List<Object?> get props => [quality];
}

class UpdateAutoPlayWifiEvent extends SettingsEvent {
  final bool value;
  const UpdateAutoPlayWifiEvent(this.value);
  @override
  List<Object?> get props => [value];
}

class UpdateDataSaverEvent extends SettingsEvent {
  final bool value;
  const UpdateDataSaverEvent(this.value);
  @override
  List<Object?> get props => [value];
}
