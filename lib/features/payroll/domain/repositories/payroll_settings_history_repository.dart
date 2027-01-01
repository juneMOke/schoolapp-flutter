import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/settings/payroll_settings_version.dart';

/// Les enregistrements du barème, du plus récent au plus ancien. En ligne.
abstract class PayrollSettingsHistoryRepository {
  Future<Either<Failure, List<PayrollSettingsVersion>>> versions();
}
