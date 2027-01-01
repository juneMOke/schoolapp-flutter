import 'package:school_app_flutter/features/academics/domain/entities/notation/intitule_colonne.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/type_evaluation.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/academics_notation_visuals.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/cours_notation_view_model.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Libellés localisés dérivés du view-model (centralisés pour cohérence entre
/// les onglets, la frise, le panneau et le relevé).

/// Libellé d'un type d'évaluation (eyebrow de l'en-tête, cartes de type).
String typeEvaluationLabel(AppLocalizations l10n, TypeEvaluation type) =>
    switch (type) {
      TypeEvaluation.interro => l10n.evalTypeInterro,
      TypeEvaluation.devoir => l10n.evalTypeDevoir,
      TypeEvaluation.examen => l10n.evalTypeExamen,
      TypeEvaluation.unknown => l10n.evalTypeInterro,
    };

/// Libellé d'une période scolaire selon le découpage : « Semestre N » /
/// « Trimestre N ». Partagé par les onglets de la page détail et la cascade de
/// la modale de création (qui travaille sur `PeriodeNotation`, sans view-model).
String periodeScolaireLabel(
  AppLocalizations l10n,
  int ordre,
  PeriodeDecoupage decoupage,
) => switch (decoupage) {
  PeriodeDecoupage.semestre => l10n.courseDetailSemesterLabel(ordre),
  PeriodeDecoupage.trimestre => l10n.courseDetailTrimesterLabel(ordre),
};

/// Libellé d'un onglet de premier niveau (spec §2), dérivé du [PeriodeVm].
String periodeLabel(AppLocalizations l10n, PeriodeVm periode) =>
    periodeScolaireLabel(l10n, periode.ordre, periode.decoupage);

/// Nom du découpage au singulier, pour le libellé de champ « période scolaire »
/// de la modale de création : « Semestre » / « Trimestre » (dynamique).
String decoupageFieldLabel(AppLocalizations l10n, PeriodeDecoupage decoupage) =>
    switch (decoupage) {
      PeriodeDecoupage.semestre => l10n.evalCreateFieldSemestre,
      PeriodeDecoupage.trimestre => l10n.evalCreateFieldTrimestre,
    };

/// Libellé du backstop `422` terminal ayant rejeté une évaluation (DF-N) —
/// code porté en tête du message serveur, jamais un champ dédié.
String evalRejectionLabel(AppLocalizations l10n, String code) => switch (code) {
  'PERIOD_CLOSED' => l10n.evalRejectionPeriodClosed,
  'EXAM_NOT_ALLOWED' || 'NO_EXAM' => l10n.evalRejectionExamNotAllowed,
  'MAX_REACHED' => l10n.evalRejectionMaxReached,
  'COURS_STOPPED' => l10n.evalRejectionStopped,
  'HOMEWORK_DELIVERY_ON_TEST' => l10n.remiseRejectedNotHomework,
  _ => l10n.evalRejectionGeneric,
};

/// Libellé du motif de rejet d'une note (`NoteLineOutcome.reason`).
///
/// Depuis le back v0.17.0, un refus de validation est un code stable préfixé
/// `INVALID_` ; jusqu'à la v0.16, c'était `INVALID: <phrase>`. Le préfixe
/// `INVALID` reste donc reconnu : il couvre les lignes rangées avant la mise à
/// jour, et un code de validation que la tablette ne connaîtrait pas encore.
String noteRejectionLabel(AppLocalizations l10n, String reason) =>
    switch (reason) {
      'UNKNOWN_EVALUATION' => l10n.noteRejectionUnknownEvaluation,
      'PERIODE_CLOSE' => l10n.noteRejectionPeriodeClose,
      'COURS_STOPPED' => l10n.noteRejectionStopped,
      'NO_EXAM' => l10n.noteRejectionNoExam,
      'MAX_CHANGED' => l10n.noteRejectionMaxChanged,
      'EVALUATION_CONTEXT_UNAVAILABLE' => l10n.noteRejectionContextUnavailable,
      'INVALID_NOTE_POINTS_MISSING' => l10n.noteRejectionPointsMissing,
      'INVALID_NOTE_POINTS_OUT_OF_RANGE' => l10n.noteRejectionPointsOutOfRange,
      'INVALID_NOTE_COMMENT_TOO_LONG' => l10n.noteRejectionCommentTooLong,
      _ when reason.startsWith('INVALID') => l10n.noteRejectionInvalid,
      _ => l10n.noteRejectionGeneric,
    };

/// Libellé d'un pas de la frise : le nom que la grille lui donne (« Étape 3 »),
/// sinon, d'un serveur plus ancien, « Période N » ou « Examen ».
String bucketLabel(AppLocalizations l10n, BucketVm bucket) =>
    bucket.intitule?.libelle ??
    switch (bucket.kind) {
      BucketKind.sousPeriode => l10n.courseDetailPeriodLabel(bucket.ordre),
      BucketKind.examen => l10n.courseDetailExamLabel,
    };

/// Libellé d'une sous-période dans un choix (création d'évaluation, programme
/// de cours) : le nom de la grille, sinon « Période N ».
String sousPeriodeLabel(
  AppLocalizations l10n,
  int ordre,
  IntituleColonne? intitule,
) => intitule?.libelle ?? l10n.courseDetailPeriodLabel(ordre);

String statutLabel(AppLocalizations l10n, BucketStatut statut) =>
    switch (statut) {
      BucketStatut.closed => l10n.courseDetailStatutClosed,
      BucketStatut.current => l10n.courseDetailStatutCurrent,
      BucketStatut.upcoming => l10n.courseDetailStatutUpcoming,
    };
