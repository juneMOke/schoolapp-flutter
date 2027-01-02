import 'package:school_app_flutter/features/academics/domain/entities/notation/cours_notation_detail.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/periode_notation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/sous_periode_notation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/statut_periode.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/type_evaluation.dart';

/// Règles de la modale de création (spec §2-§5) sur une cible donnée : la
/// période et la sous-période choisies, le type, la date.
///
/// Pur et sans état : le formulaire le reconstruit à chaque saisie.
class EvalCreationRules {
  final CoursNotationDetail detail;
  final TypeEvaluation type;
  final String? periodeId;
  final String? sousPeriodeId;
  final DateTime? date;

  const EvalCreationRules({
    required this.detail,
    required this.type,
    required this.periodeId,
    required this.sousPeriodeId,
    required this.date,
  });

  List<PeriodeNotation> get periodes => detail.periodes;

  bool get isExamen => type == TypeEvaluation.examen;

  PeriodeNotation? get periode {
    for (final p in periodes) {
      if (p.periodeScolaireId == periodeId) return p;
    }
    return null;
  }

  SousPeriodeNotation? get sousPeriode {
    for (final sp in periode?.sousPeriodes ?? const <SousPeriodeNotation>[]) {
      if (sp.sousPeriodeId == sousPeriodeId) return sp;
    }
    return null;
  }

  /// La première période encore OUVERTE (repli sur la première), pour ne pas
  /// ouvrir le formulaire sur une cible verrouillée quand un choix valide
  /// existe.
  static PeriodeNotation? defaultPeriode(List<PeriodeNotation> periodes) {
    if (periodes.isEmpty) return null;
    return periodes.firstWhere(
      (p) => p.statut != StatutPeriode.cloturee,
      orElse: () => periodes.first,
    );
  }

  /// Id de la première sous-période OUVERTE de [periode] (repli sur la
  /// première ; `null` si aucune).
  static String? defaultSousPeriodeId(PeriodeNotation periode) {
    final sps = periode.sousPeriodes;
    if (sps.isEmpty) return null;
    return sps
        .firstWhere(
          (s) => s.statut != StatutPeriode.cloturee,
          orElse: () => sps.first,
        )
        .sousPeriodeId;
  }

  bool get isPeriodeClosed => periode?.statut == StatutPeriode.cloturee;

  bool get isSousPeriodeClosed => sousPeriode?.statut == StatutPeriode.cloturee;

  /// Cible verrouillée : on n'ajoute pas d'évaluation à une période clôturée.
  /// Examen → la période scolaire ; journalière → la sous-période (ou son
  /// parent clôturé, par sécurité).
  bool get isTargetClosed =>
      isExamen ? isPeriodeClosed : isPeriodeClosed || isSousPeriodeClosed;

  /// Un seul examen par cours et par semestre ; interrogations et devoirs n'ont
  /// pas de limite. Un examen que le serveur a refusé n'existe pas pour lui.
  bool get isExamTaken {
    final exam = periode?.examen;
    return isExamen && exam != null && exam.rejectionCode == null;
  }

  /// Type EXAMEN grisé si la branche n'a pas d'examen
  /// (`maxExamenParPeriodeScolaire` à 0, ou `null` avant la bascule du barème),
  /// ou si le serveur dit qu'aucune période du cours n'en a
  /// (`intituleExamen: null`, seul signe disponible en ligne, sans plafonds).
  /// Plafonds pas encore en cache et serveur muet → pas de grisage.
  Set<TypeEvaluation> get disabledTypes {
    final plafonds = detail.plafonds;
    final sansExamen =
        (plafonds != null && plafonds.sansExamen) ||
        (detail.periodes.isNotEmpty &&
            detail.periodes.every((p) => !p.intituleExamen.exists));
    return sansExamen ? const {TypeEvaluation.examen} : const {};
  }

  /// Pas d'examen pour ce cours sur la période choisie : la direction l'a
  /// déclaré « sans examen », ou la grille n'en prévoit pas.
  bool get isExamenAbsent =>
      isExamen && !(periode?.intituleExamen.exists ?? true);

  /// Rattachement présent pour le type choisi.
  bool get hasTarget => isExamen
      ? periodeId != null && periodeId!.isNotEmpty
      : sousPeriodeId != null && sousPeriodeId!.isNotEmpty;

  /// La cible accepte une évaluation de ce type.
  bool get isTargetOpen =>
      !isTargetClosed &&
      !isExamTaken &&
      !isExamenAbsent &&
      !disabledTypes.contains(type);
}
