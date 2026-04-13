import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/usecases/get_settings_usecase.dart';
import '../../domain/usecases/save_settings_usecase.dart';

part 'settings_event.dart';
part 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final GetSettingsUseCase getSettingsUseCase;
  final SaveSettingsUseCase saveSettingsUseCase;

  SettingsBloc(this.getSettingsUseCase, this.saveSettingsUseCase)
      : super(SettingsInitial()) {
    on<LoadSettingsEvent>(_onLoad);
    on<UpdateThemeEvent>(_onTheme);
    on<UpdateQualityEvent>(_onQuality);
    on<UpdateAutoPlayWifiEvent>(_onAutoPlayWifi);
    on<UpdateDataSaverEvent>(_onDataSaver);
  }

  Future<void> _onLoad(
      LoadSettingsEvent event, Emitter<SettingsState> emit) async {
    final result = await getSettingsUseCase();
    result.fold(
      (_) => emit(const SettingsLoaded(settings: AppSettings())),
      (settings) => emit(SettingsLoaded(settings: settings)),
    );
  }

  Future<void> _save(AppSettings settings, Emitter<SettingsState> emit) async {
    emit(SettingsLoaded(settings: settings));
    await saveSettingsUseCase(settings);
  }

  Future<void> _onTheme(
      UpdateThemeEvent event, Emitter<SettingsState> emit) async {
    if (state is! SettingsLoaded) return;
    final current = (state as SettingsLoaded).settings;
    await _save(current.copyWith(themeMode: event.themeMode), emit);
  }

  Future<void> _onQuality(
      UpdateQualityEvent event, Emitter<SettingsState> emit) async {
    if (state is! SettingsLoaded) return;
    final current = (state as SettingsLoaded).settings;
    await _save(current.copyWith(defaultQuality: event.quality), emit);
  }

  Future<void> _onAutoPlayWifi(
      UpdateAutoPlayWifiEvent event, Emitter<SettingsState> emit) async {
    if (state is! SettingsLoaded) return;
    final current = (state as SettingsLoaded).settings;
    await _save(current.copyWith(autoPlayOnWifiOnly: event.value), emit);
  }

  Future<void> _onDataSaver(
      UpdateDataSaverEvent event, Emitter<SettingsState> emit) async {
    if (state is! SettingsLoaded) return;
    final current = (state as SettingsLoaded).settings;
    await _save(current.copyWith(dataSaverMode: event.value), emit);
  }
}
