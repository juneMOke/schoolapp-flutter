import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/api_error_parser.dart';
import 'package:school_app_flutter/core/staff/local/payroll_settings_seed.dart';
import 'package:school_app_flutter/features/payroll/data/local/payroll_settings_dao.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_settings_json.dart';
import 'package:school_app_flutter/features/payroll/data/sync/payroll_sync_api.dart';
import 'package:school_app_flutter/features/payroll/data/sync/payroll_write_requests.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_rule.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_settings.dart';
import 'package:school_app_flutter/features/payroll/domain/repositories/payroll_payment_repository.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_refusal.dart';
import 'package:school_app_flutter/features/staff/data/repositories/staff_local_writer.dart';

/// Les réglages de paie, en ligne : ni file, ni rejeu. Rien ne s'écrit sur la
/// tablette tant que le serveur n'a pas répondu.
class PayrollOnlineSettingsRepositoryImpl
    implements PayrollOnlineSettingsRepository {
  final PayrollSyncApi _api;
  final PayrollSettingsDao _dao;
  final StaffLocalWriter _writer;
  final Map<String, dynamic> _extras;
  final DateTime Function() _now;

  const PayrollOnlineSettingsRepositoryImpl({
    required PayrollSyncApi api,
    required PayrollSettingsDao dao,
    required StaffLocalWriter writer,
    required Map<String, dynamic> extras,
    DateTime Function() now = DateTime.now,
  }) : _api = api,
       _dao = dao,
       _writer = writer,
       _extras = extras,
       _now = now;

  @override
  Future<Either<Failure, PayrollSettings>> save(
    PayrollSettings settings,
  ) async {
    final session = _writer.session();
    if (session == null) return const Left(StaffLocalWriter.noSession);
    final now = _now();
    final body = PayrollSettingsRequestDto(
      settings: PayrollSettingsDao.toSeed(settings),
      clientUpdatedAt: now.toUtc().toIso8601String(),
      authorId: session.authorId,
    ).toJson();
    body['settings'] = {
      ...body['settings'] as Map<String, dynamic>,
      if (settings.payments.isServed)
        'payments': PayrollPaymentSettingsJson.encode(settings.payments),
      'expectedVersion': ?settings.version,
    };
    try {
      final served = PayrollSettingsSeed.tryParse(
        await _api.putSettings(_extras, body),
      );
      if (served != null) {
        await _dao.applySeed(
          served,
          schoolId: session.schoolId,
          nowMs: now.millisecondsSinceEpoch,
        );
      }
      return Right(await _dao.read(session.schoolId));
    } on DioException catch (e) {
      return Left(
        ApiErrorParser.detailCodeOf(e.response) ==
                PayrollPaymentRefusal.settingsChanged
            ? PayrollPaymentRuleFailure(PayrollPaymentRule.settingsChanged)
            : ApiErrorParser.failureOf(e),
      );
    } catch (e) {
      return Left(StorageFailure('Réglages de paie : $e'));
    }
  }
}
