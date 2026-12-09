import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/recouvrement/domain/rules/recovery_rule.dart';

/// Écrit la règle « en ordre » présélectionnée par l'école (Recouvrement v3,
/// § 1.5). En ligne seulement : c'est un réglage de direction, pas un geste de
/// guichet, et le PUT se rejoue sans risque.
abstract class RecoverySettingsRepository {
  /// Seules [RecoveryRuleKind.fullySettled] et
  /// [RecoveryRuleKind.exigibleSettled] sont admises par le serveur.
  Future<Either<Failure, RecoveryRuleKind>> saveDefaultRule(
    RecoveryRuleKind rule,
  );
}
