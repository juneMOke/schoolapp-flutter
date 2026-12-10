import 'package:school_app_flutter/features/class_results/domain/entities/class_results_header.dart';
import 'package:school_app_flutter/features/classes/domain/entities/classroom_member.dart';
import 'package:school_app_flutter/features/results_dashboard/data/wire/results_wire_read.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_blocks.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_header.dart';

typedef _R = ResultsWireRead;

/// L'en-tête de §3 et §4, et l'identité d'un élève.
abstract final class ClassResultsHeaderWire {
  static ClassResultsHeader header(Object? raw) {
    final json = _R.map(raw);
    return ClassResultsHeader(
      anneeScolaire: _R.textOrNull(json['anneeScolaire']) ?? '',
      academicYearId: _R.textOrNull(json['academicYearId']),
      classroomId: _R.text(json['classroomId']),
      classe: _R.textOrNull(json['classe']) ?? '',
      levelId: _R.textOrNull(json['levelId']),
      niveau: _R.textOrNull(json['niveau']),
      cycleId: _R.textOrNull(json['cycleId']),
      cycle: _R.textOrNull(json['cycle']),
      rythme: ResultsRythme.fromWire(json['rythme']),
      cibleKey: _R.text(json['cibleKey']),
      cibleCode: _R.textOrNull(json['cibleCode']),
      cibleLibelle: _R.textOrNull(json['cibleLibelle']) ?? '',
      cibleStatut: ResultsStatut.fromWire(json['cibleStatut']),
      provisoire: _R.flag(json['provisoire']),
      motifs: [for (final item in _R.list(json['motifs'])) ?_motif(item)],
      ciblesOffertes: [
        for (final item in _R.list(json['ciblesOffertes']))
          ResultsCibleOption(
            cibleKey: _R.text(_R.map(item)['cibleKey']),
            code: _R.textOrNull(_R.map(item)['code']),
            libelle: _R.textOrNull(_R.map(item)['libelle']) ?? '',
            statut: ResultsStatut.fromWire(_R.map(item)['statut']),
          ),
      ],
      vide: _R.flag(json['vide']),
      seuil: _R.intOr(json['seuil'], ResultsHeader.defaultSeuil),
      effectif: _R.intOr(json['effectif'], 0),
      elevesClasses: _R.intOr(json['elevesClasses'], 0),
      moyenne: _R.number(json['moyenne']),
      tauxReussite: _R.number(json['tauxReussite']),
      reussites: _R.intOr(json['reussites'], 0),
      echecs: _R.intOr(json['echecs'], 0),
      placeNiveau: _levelPlace(json['placeNiveau']),
      comparaison: comparison(json['comparaison']),
      aujourdhui: _R.textOrNull(json['aujourdhui']),
      situationAt: _R.instant(json['situationAt']),
    );
  }

  static ResultsComparison? comparison(Object? raw) {
    final json = _R.mapOrNull(raw);
    if (json == null) return null;
    return ResultsComparison(
      cibleKey: _R.textOrNull(json['cibleKey']),
      code: _R.textOrNull(json['code']) ?? _R.textOrNull(json['libelle']) ?? '',
      libelle: _R.textOrNull(json['libelle']) ?? '',
      moyenneDeltaPts: _R.number(json['moyenneDeltaPts']),
      tauxDeltaPts: _R.number(json['tauxDeltaPts']),
    );
  }

  static ClassResultsIdentity identity(Map<String, dynamic> json) {
    final genre = _R.textOrNull(json['genre']);
    return ClassResultsIdentity(
      studentId: _R.text(json['studentId']),
      nom: _R.textOrNull(json['nom']) ?? '',
      postnom: _R.textOrNull(json['postnom']),
      prenom: _R.textOrNull(json['prenom']),
      genre: genre == null ? null : ClassroomMemberGender.fromApiValue(genre),
    );
  }

  /// Un motif au code inconnu est ignoré : un ajout du serveur ne casse pas
  /// la page (le badge suit `provisoire`, jamais la liste).
  static ClassResultsMotif? _motif(Object? raw) {
    final json = _R.mapOrNull(raw);
    final code = ClassResultsMotifCode.fromWire(json?['code']);
    if (json == null || code == null) return null;
    return ClassResultsMotif(
      code: code,
      cibleKey: _R.textOrNull(json['cibleKey']),
      libelle: _R.textOrNull(json['libelle']),
      saisis: _R.intOrNull(json['saisis']),
      total: _R.intOrNull(json['total']),
      nombre: _R.intOrNull(json['nombre']),
    );
  }

  static ClassResultsLevelPlace? _levelPlace(Object? raw) {
    final json = _R.mapOrNull(raw);
    final place = _R.intOrNull(json?['place']);
    if (json == null || place == null) return null;
    return ClassResultsLevelPlace(
      place: place,
      exAequo: _R.flag(json['exAequo']),
      classes: _R.intOr(json['classes'], 0),
      moyenneNiveau: _R.number(json['moyenneNiveau']),
    );
  }
}
