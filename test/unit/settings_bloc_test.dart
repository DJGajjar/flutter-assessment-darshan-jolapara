import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:reel_flow/core/error/failures.dart';
import 'package:reel_flow/features/settings/domain/entities/app_settings.dart';
import 'package:reel_flow/features/settings/domain/usecases/get_settings_usecase.dart';
import 'package:reel_flow/features/settings/domain/usecases/save_settings_usecase.dart';
import 'package:reel_flow/features/settings/presentation/bloc/settings_bloc.dart';

class MockGetSettingsUseCase extends Mock implements GetSettingsUseCase {}

class MockSaveSettingsUseCase extends Mock implements SaveSettingsUseCase {}

void main() {
  late SettingsBloc bloc;
  late MockGetSettingsUseCase mockGet;
  late MockSaveSettingsUseCase mockSave;

  const tSettings = AppSettings();

  setUp(() {
    mockGet = MockGetSettingsUseCase();
    mockSave = MockSaveSettingsUseCase();
    bloc = SettingsBloc(mockGet, mockSave);
  });

  tearDown(() => bloc.close());

  group('SettingsBloc', () {
    test('initial state is SettingsInitial', () {
      expect(bloc.state, isA<SettingsInitial>());
    });

    blocTest<SettingsBloc, SettingsState>(
      'emits SettingsLoaded on LoadSettingsEvent success',
      build: () {
        when(() => mockGet()).thenAnswer((_) async => const Right(tSettings));
        return bloc;
      },
      act: (b) => b.add(LoadSettingsEvent()),
      expect: () => [isA<SettingsLoaded>()],
    );

    blocTest<SettingsBloc, SettingsState>(
      'emits SettingsLoaded with defaults on failure',
      build: () {
        when(() => mockGet())
            .thenAnswer((_) async => const Left(CacheFailure()));
        return bloc;
      },
      act: (b) => b.add(LoadSettingsEvent()),
      expect: () => [isA<SettingsLoaded>()],
    );

    blocTest<SettingsBloc, SettingsState>(
      'UpdateThemeEvent updates themeMode',
      build: () {
        when(() => mockSave(any())).thenAnswer((_) async => const Right(unit));
        return bloc;
      },
      seed: () => const SettingsLoaded(settings: tSettings),
      act: (b) => b.add(const UpdateThemeEvent(ThemeMode.dark)),
      expect: () => [
        isA<SettingsLoaded>().having(
          (s) => s.settings.themeMode,
          'themeMode',
          ThemeMode.dark,
        ),
      ],
    );

    blocTest<SettingsBloc, SettingsState>(
      'UpdateQualityEvent updates defaultQuality',
      build: () {
        when(() => mockSave(any())).thenAnswer((_) async => const Right(unit));
        return bloc;
      },
      seed: () => const SettingsLoaded(settings: tSettings),
      act: (b) => b.add(const UpdateQualityEvent(VideoQuality.q720p)),
      expect: () => [
        isA<SettingsLoaded>().having(
          (s) => s.settings.defaultQuality,
          'quality',
          VideoQuality.q720p,
        ),
      ],
    );

    blocTest<SettingsBloc, SettingsState>(
      'UpdateDataSaverEvent toggles dataSaverMode',
      build: () {
        when(() => mockSave(any())).thenAnswer((_) async => const Right(unit));
        return bloc;
      },
      seed: () => const SettingsLoaded(settings: tSettings),
      act: (b) => b.add(const UpdateDataSaverEvent(true)),
      expect: () => [
        isA<SettingsLoaded>().having(
          (s) => s.settings.dataSaverMode,
          'dataSaverMode',
          true,
        ),
      ],
    );
  });
}
