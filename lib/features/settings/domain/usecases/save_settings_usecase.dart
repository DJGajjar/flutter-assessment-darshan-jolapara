import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/app_settings.dart';
import '../repositories/settings_repository.dart';

class SaveSettingsUseCase {
  final SettingsRepository repository;
  const SaveSettingsUseCase(this.repository);
  Future<Either<Failure, Unit>> call(AppSettings settings) =>
      repository.saveSettings(settings);
}
