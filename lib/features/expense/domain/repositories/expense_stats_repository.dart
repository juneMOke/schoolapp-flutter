import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_stats_dashboard.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_stats_window.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';

/// Dépenses ▸ Tableau de bord — 100 % en ligne, rien n'est mis en cache, rien
/// de local n'est ajouté aux chiffres du serveur.
abstract class ExpenseStatsRepository {
  /// Les chiffres de la fenêtre, sous `expense.read`.
  Future<Either<Failure, ExpenseStatsDashboard>> dashboard(
    ExpenseStatsWindow window,
  );

  /// L'id de l'année scolaire **précédente** (référentiel local), pour
  /// remonter d'une année ; `null` si l'école n'en a pas.
  Future<String?> previousAcademicYearId();

  /// Les types du référentiel local, par id — couleur, icône et libellé
  /// court des postes. Vide s'ils ne se lisent pas : l'écran retombe alors
  /// sur le libellé du serveur.
  Future<Map<String, ExpenseType>> localTypes();
}
