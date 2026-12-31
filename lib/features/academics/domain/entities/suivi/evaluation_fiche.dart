import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/type_evaluation.dart';

/// La fiche d'une évaluation — ce que « Date et barème » modifie, hors durée,
/// maximum et programme, qui restent au sujet. Elle part entière.
///
/// Rattachement temporel exclusif : un examen porte [periodeScolaireId] seul,
/// une interrogation ou un devoir [sousPeriodeId] seul.
class EvaluationFiche extends Equatable {
  final TypeEvaluation type;

  /// Jour de l'épreuve (sans heure).
  final DateTime date;
  final int poids;
  final String? sousPeriodeId;
  final String? periodeScolaireId;

  /// Nul efface le titre : l'écran dérive alors un nom.
  final String? titre;
  final List<String> chapitreIds;

  const EvaluationFiche.journaliere({
    required this.type,
    required this.date,
    required this.poids,
    required String this.sousPeriodeId,
    this.titre,
    this.chapitreIds = const [],
  }) : periodeScolaireId = null,
       assert(type != TypeEvaluation.examen);

  const EvaluationFiche.examen({
    required this.date,
    required this.poids,
    required String this.periodeScolaireId,
    this.titre,
    this.chapitreIds = const [],
  }) : type = TypeEvaluation.examen,
       sousPeriodeId = null;

  @override
  List<Object?> get props => [
    type,
    date,
    poids,
    sousPeriodeId,
    periodeScolaireId,
    titre,
    chapitreIds,
  ];
}
