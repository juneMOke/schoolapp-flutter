import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/direction_touch.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/statut_note.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/type_evaluation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/evaluation_marks.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/evaluation_publication.dart';

/// Où en est une évaluation, du point de vue de l'enseignant.
enum EvaluationStage {
  /// Le serveur a refusé sa création : elle n'existe que sur cette tablette.
  refused,

  /// Pas encore annoncée aux parents.
  draft,
  upcoming,
  today,

  /// L'épreuve est passée, des notes manquent.
  toGrade,

  /// Toutes les notes sont saisies, les parents ne les voient pas encore.
  toPublish,
  published,
}

/// Une évaluation suivie par son enseignant : sa fiche, ses notes et ce que
/// les parents en voient.
class TrackedEvaluation extends Equatable {
  final String id;
  final String coursId;
  final TypeEvaluation type;

  /// Titre stocké ; nul pour l'historique, l'écran dérive alors un nom.
  final String? titre;

  /// Jour de l'épreuve (UTC, sans heure).
  final DateTime date;
  final double maxPoints;
  final int poids;
  final String? sousPeriodeId;
  final String? periodeScolaireId;
  final List<String> chapitreIds;
  final int? dureeMinutes;

  final bool brouillon;
  final DateTime? annonceLe;
  final String? sourceEvaluationId;
  final bool variante;

  final EvaluationMarks marks;

  /// Ce qui est saisi, par élève ; un élève sans saisie n'y est pas.
  final Map<String, StatutNote> statuts;
  final EvaluationPublications publications;

  /// Refus de la création, puis du dernier geste (fiche, annonce).
  final String? rejectionCode;
  final String? cadreRejectionCode;
  final String? annonceRejectionCode;

  /// Son cours est arrêté : plus rien n'est à faire ni à venir.
  final bool coursArrete;

  /// Le dernier geste de la direction dessus ; nul si elle n'y a pas touché.
  final DirectionTouch? direction;

  const TrackedEvaluation({
    required this.id,
    required this.coursId,
    required this.type,
    required this.date,
    required this.maxPoints,
    required this.poids,
    this.titre,
    this.sousPeriodeId,
    this.periodeScolaireId,
    this.chapitreIds = const [],
    this.dureeMinutes,
    this.brouillon = false,
    this.annonceLe,
    this.sourceEvaluationId,
    this.variante = false,
    this.marks = const EvaluationMarks(),
    this.statuts = const {},
    this.publications = EvaluationPublications.none,
    this.rejectionCode,
    this.cadreRejectionCode,
    this.annonceRejectionCode,
    this.coursArrete = false,
    this.direction,
  });

  /// Une note saisie sur un brouillon l'annonce : le serveur fait de même.
  bool get isDraft => brouillon && marks.entered == 0;

  /// La fiche ne change plus dès qu'une note est saisie.
  bool get isLocked => marks.entered > 0;

  int daysFrom(DateTime today) =>
      date.difference(DateTime.utc(today.year, today.month, today.day)).inDays;

  /// [today] : le jour de l'école, pas celui de la tablette.
  EvaluationStage stageOn(DateTime today) {
    if (rejectionCode != null) return EvaluationStage.refused;
    if (publications.notes != null) return EvaluationStage.published;
    if (isDraft) return EvaluationStage.draft;
    if (marks.isComplete) return EvaluationStage.toPublish;
    final days = daysFrom(today);
    if (days > 0) return EvaluationStage.upcoming;
    if (days == 0 && marks.entered == 0) return EvaluationStage.today;
    return EvaluationStage.toGrade;
  }

  /// Des notes à saisir ou à publier. Un brouillon dont le jour est passé
  /// attend lui aussi ses notes ; une classe sans élève n'attend rien.
  bool isTodoOn(DateTime today) => switch (stageOn(today)) {
    _ when coursArrete => false,
    EvaluationStage.toGrade => marks.expected > 0,
    EvaluationStage.toPublish => true,
    EvaluationStage.draft => daysFrom(today) < 0 && marks.expected > 0,
    _ => false,
  };

  /// L'épreuve est à venir, aujourd'hui compris.
  bool isComingOn(DateTime today) => switch (stageOn(today)) {
    _ when coursArrete => false,
    EvaluationStage.upcoming || EvaluationStage.today => true,
    EvaluationStage.draft => daysFrom(today) >= 0,
    _ => false,
  };

  /// Les notes s'ouvrent le jour de l'épreuve, tant que tout n'est pas publié.
  bool canGradeOn(DateTime today) =>
      rejectionCode == null && marks.expected > 0 && daysFrom(today) <= 0;

  @override
  List<Object?> get props => [
    id,
    coursId,
    type,
    titre,
    date,
    maxPoints,
    poids,
    sousPeriodeId,
    periodeScolaireId,
    chapitreIds,
    dureeMinutes,
    brouillon,
    annonceLe,
    sourceEvaluationId,
    variante,
    marks,
    statuts,
    publications,
    rejectionCode,
    cadreRejectionCode,
    annonceRejectionCode,
    coursArrete,
    direction,
  ];
}

/// Une ligne de note, telle que les calculs la lisent.
typedef MarkEntry = ({String studentId, StatutNote statut, double? points});
