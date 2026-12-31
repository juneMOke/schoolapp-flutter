import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/online_guard.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/features/payroll/data/settings/payroll_settings_history_api.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/settings/payroll_settings_version.dart';
import 'package:school_app_flutter/features/payroll/domain/repositories/payroll_settings_history_repository.dart';

class PayrollSettingsHistoryRepositoryImpl
    implements PayrollSettingsHistoryRepository {
  final PayrollSettingsHistoryApi _api;
  final ConnectivityService _connectivity;
  final Map<String, dynamic> _requiredAuth;

  const PayrollSettingsHistoryRepositoryImpl({
    required PayrollSettingsHistoryApi api,
    required ConnectivityService connectivity,
    required Map<String, dynamic> requiredAuth,
  }) : _api = api,
       _connectivity = connectivity,
       _requiredAuth = requiredAuth;

  @override
  Future<Either<Failure, List<PayrollSettingsVersion>>> versions() async {
    if (!await _connectivity.isOnline()) {
      return const Left(NetworkFailure('Aucune connexion.'));
    }
    return guardOnline(() async => parse(await _api.versions(_requiredAuth)));
  }

  /// Une liste illisible est une erreur, pas un historique vide.
  static List<PayrollSettingsVersion> parse(Object? body) => [
    for (final raw in body! as List<dynamic>)
      PayrollSettingsVersion(
        rank: ((raw as Map<String, dynamic>)['rank'] as num).toInt(),
        current: raw['current'] as bool? ?? false,
        at: raw['at'] as String,
        authorName: switch (raw['by']) {
          {'name': final String name} when name.trim().isNotEmpty => name,
          _ => null,
        },
        changes: [
          for (final change in raw['changes'] as List<dynamic>? ?? const [])
            PayrollSettingChange(
              field: (change as Map<String, dynamic>)['field'] as String,
              before: change['before'],
              after: change['after'],
            ),
        ],
      ),
  ];
}
