import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_history.dart';

/// Les années passées de l'école que le tableau de bord du Recouvrement peut
/// relire (v3, § 4) — lues dans le référentiel local, jamais purgé.
abstract class RecoveryPastYearsReader {
  /// Les années de l'école de [currentYearId] qui ont commencé avant elle, de
  /// la plus récente à la plus ancienne. Vide si rien n'est connu.
  Future<List<RecoveryPastYear>> pastAcademicYears(String currentYearId);
}
