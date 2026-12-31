import 'package:school_app_flutter/features/class_journal/domain/entities/journal_fields.dart';

/// Où en est l'écriture d'une séance.
enum JournalFill { empty, inProgress, filled }

/// Une séance est **renseignée** avec un objectif et un contenu ; depuis
/// [evaluationRequiredFrom], il lui faut aussi une évaluation. Le jour qui
/// compte est celui de la séance, jamais celui de la saisie : une page tenue
/// avant la bascule ne se rouvre pas.
///
/// La même règle vit au serveur, contre les mêmes vecteurs
/// (`journal-state-vectors.json`).
class JournalFillRule {
  /// `null` : l'évaluation n'est exigée nulle part.
  final DateTime? evaluationRequiredFrom;

  const JournalFillRule({this.evaluationRequiredFrom});

  bool requiresEvaluation(DateTime day) {
    final from = evaluationRequiredFrom;
    return from != null && !day.isBefore(from);
  }

  JournalFill of(
    JournalFields fields, {
    required String? chapitreId,
    required DateTime date,
  }) {
    if (fields.isBlank && chapitreId == null) return JournalFill.empty;
    return missing(fields, date: date).isEmpty
        ? JournalFill.filled
        : JournalFill.inProgress;
  }

  /// Ce qui manque encore pour que la séance soit renseignée.
  Set<JournalRequirement> missing(
    JournalFields fields, {
    required DateTime date,
  }) => {
    if (fields.objectif.trim().isEmpty) JournalRequirement.objectif,
    if (fields.contenu.trim().isEmpty) JournalRequirement.contenu,
    if (requiresEvaluation(date) && fields.evaluation.trim().isEmpty)
      JournalRequirement.evaluation,
  };
}

/// Les rubriques sans lesquelles une séance reste en cours.
enum JournalRequirement { objectif, contenu, evaluation }
