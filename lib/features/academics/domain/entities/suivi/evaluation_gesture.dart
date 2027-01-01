/// Un geste qui change une évaluation après sa création, sans passer par le
/// sujet. Chacun a son horloge et son dernier enregistrement gagnant.
enum EvaluationGesture {
  /// « Date et barème » : type, date, poids, période, titre, chapitres.
  cadre('ACADEMICS_EVALUATION_CADRE', 'cadre'),

  /// Annoncer aux parents, ou remettre en brouillon.
  annonce('ACADEMICS_EVALUATION_ANNONCE', 'annonce');

  const EvaluationGesture(this.aggregateType, this.column);

  /// Type d'agrégat d'outbox.
  final String aggregateType;

  /// Préfixe des colonnes locales (`cadre_pending`, …) et segment de route.
  final String column;

  /// Une entrée d'outbox par évaluation et par geste : la dernière remplace.
  String outboxId(String evaluationId) => '$aggregateType:$evaluationId';
}

/// Codes de refus définitif des deux gestes (`detailCode` d'un 422).
abstract final class EvaluationGestureCodes {
  /// Une note, une publication ou une copie déposée empêche le retour en
  /// brouillon, ou le changement de type.
  static const String alreadyUsed = 'EVALUATION_ALREADY_USED';

  /// Une note est saisie : la fiche ne change plus.
  static const String locked = 'EVALUATION_LOCKED';
  static const String periodClosed = 'PERIOD_CLOSED';
  static const String examNotAllowed = 'EXAM_NOT_ALLOWED';
  static const String noExam = 'NO_EXAM';
  static const String maxReached = 'MAX_REACHED';
  static const String chapitreMismatch = 'CHAPITRE_COURS_MISMATCH';

  /// Le cours a été arrêté entre-temps.
  static const String coursStopped = 'COURS_STOPPED';

  /// Refus sans code métier.
  static const String rejected = 'REJECTED';

  static const Set<String> known = {
    alreadyUsed,
    locked,
    periodClosed,
    examNotAllowed,
    noExam,
    maxReached,
    chapitreMismatch,
    coursStopped,
  };
}
