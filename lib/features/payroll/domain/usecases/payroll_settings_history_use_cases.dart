import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/settings/payroll_settings_version.dart';
import 'package:school_app_flutter/features/payroll/domain/repositories/payroll_settings_history_repository.dart';

/// Qui a changé quoi dans le barème, et quand.
class GetPayrollSettingsVersionsUseCase {
  final PayrollSettingsHistoryRepository _repository;

  const GetPayrollSettingsVersionsUseCase(this._repository);

  Future<Either<Failure, List<PayrollSettingsVersion>>> call() =>
      _repository.versions();
}
