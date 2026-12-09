import 'package:school_app_flutter/features/recouvrement/domain/rules/recovery_rule.dart';

/// Lit la règle « en ordre » que l'école présélectionne (Recouvrement v3,
/// § 1.5), descendue par le référentiel.
///
/// C'est **seulement** une présélection : l'écran l'envoie ensuite en clair
/// dans `rule`, le serveur ne l'applique jamais de lui-même. `null` tant que
/// le référentiel ne l'a pas dite (serveur d'avant la v3, ou pas encore tiré).
abstract class RecoverySettingsReader {
  Future<RecoveryRuleKind?> defaultRecoveryRule();
}
