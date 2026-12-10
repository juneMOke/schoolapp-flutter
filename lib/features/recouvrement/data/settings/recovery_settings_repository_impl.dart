import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/online_guard.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/recouvrement/domain/repositories/recovery_settings_repository.dart';
import 'package:school_app_flutter/features/recouvrement/domain/rules/recovery_rule.dart';

/// `PUT /api/v1/schools/{schoolId}/recovery-settings`, puis la règle acceptée
/// rangée tout de suite dans le référentiel local : le tableau de bord la
/// présélectionne dès la prochaine ouverture, sans attendre un tirage.
class RecoverySettingsRepositoryImpl implements RecoverySettingsRepository {
  final Dio _dio;
  final Map<String, dynamic> _extras;
  final CurrentUserContext _currentUser;
  final Future<void> Function(RecoveryRuleKind rule) _storeLocally;

  RecoverySettingsRepositoryImpl({
    required Dio dio,
    required Map<String, dynamic> extras,
    required CurrentUserContext currentUser,
    required Future<void> Function(RecoveryRuleKind rule) storeLocally,
  }) : _dio = dio,
       _extras = extras,
       _currentUser = currentUser,
       _storeLocally = storeLocally;

  @override
  Future<Either<Failure, RecoveryRuleKind>> saveDefaultRule(
    RecoveryRuleKind rule,
  ) async {
    // Le chemin porte l'école de la session : un autre identifiant rend 403.
    final schoolId = _currentUser.schoolId;
    if (schoolId == null) {
      return const Left(AuthFailure('Aucune école dans la session.'));
    }
    final saved = await guardOnline(() async {
      final response = await _dio.put<Object?>(
        AppConstants.schoolRecoverySettingsEndpoint.replaceFirst(
          '{schoolId}',
          schoolId,
        ),
        data: {'defaultRule': rule.wire},
        options: Options(extra: _extras),
      );
      final body = response.data;
      final wire = body is Map ? body['defaultRule'] as String? : null;
      // Un corps vide ou muet : la règle envoyée est celle qui vaut.
      return RecoveryRuleKind.fromWire(wire) ?? rule;
    });
    return saved.fold((failure) async => Left(failure), (accepted) async {
      // La photo locale qui bronche ne défait pas un réglage déjà accepté :
      // le prochain tirage du référentiel la remettra d'aplomb.
      try {
        await _storeLocally(accepted);
      } catch (_) {}
      return Right(accepted);
    });
  }
}
