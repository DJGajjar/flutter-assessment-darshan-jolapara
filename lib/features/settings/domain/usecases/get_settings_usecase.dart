import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/app_settings.dart';
import '../repositories/settings_repository.dart';

class GetSettingsUseCase {
  final SettingsRepository repository;
  const GetSettingsUseCase(this.repository);
  Future<Either<Failure, AppSettings>> call() => repository.getSettings();
}
