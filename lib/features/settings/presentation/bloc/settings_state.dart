// This file intentionally left minimal — states are declared in settings_event.dart
// as part of the settings_bloc.dart part file system.
part of 'settings_bloc.dart';

abstract class SettingsState extends Equatable {
  const SettingsState();
  @override
  List<Object?> get props => [];
}

class SettingsInitial extends SettingsState {}

class SettingsLoaded extends SettingsState {
  final AppSettings settings;
  const SettingsLoaded({required this.settings});
  ThemeMode get themeMode => settings.themeMode;
  @override
  List<Object?> get props => [settings];
}
