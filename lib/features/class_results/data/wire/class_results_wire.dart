import 'package:school_app_flutter/features/class_results/data/wire/class_results_header_wire.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_header.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_sheet.dart';
import 'package:school_app_flutter/features/results_dashboard/data/wire/results_dashboard_wire.dart';
import 'package:school_app_flutter/features/results_dashboard/data/wire/results_wire_read.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';

typedef _R = ResultsWireRead;
typedef _H = ClassResultsHeaderWire;

/// La lecture de `GET /academics/resultats-classe` (§3) et de la fiche (§4).
/// Un champ obligatoire absent lève ; un nombre absent reste `null`, jamais 0.
abstract final class ClassResultsWire {
  static ClassResults classResults(Object? raw) {
    final json = _R.map(raw);
    return ClassResults(
      entete: _H.header(json['entete']),
      frise: ResultsDashboardWire.frise(json['frise']),
      repartition: [
        for (final b in _R.list(json['repartition']))
          ResultsDashboardWire.bucket(b),
      ],
      colonnes: [for (final c in _R.list(json['colonnes'])) _column(c)],
      cours: [for (final c in _R.list(json['cours'])) _course(c)],
      parcours: [for (final s in _R.list(json['parcours'])) _step(s)],
      eleves: [for (final e in _R.list(json['eleves'])) _student(e)],
      // Absent d'une copie rangée avant la v2 : pas de moyenne en pastille.
      classesNiveau: [
        for (final c in _R.list(json['classesNiveau'])) _levelClass(c),
      ],
    );
  }

  static ClassResultsSheet sheet(Object? raw) {
    final json = _R.map(raw);
    final eleve = _R.map(json['eleve']);
    final bulletin = _R.mapOrNull(json['bulletin']) ?? const {};
    return ClassResultsSheet(
      entete: _H.header(json['entete']),
      eleve: ClassResultsSheetStudent(
        identite: _H.identity(eleve),
        nonClasse: _R.flag(eleve['nonClasse']),
        pourcentage: _R.number(eleve['pourcentage']),
        place: _R.intOrNull(eleve['place']),
        exAequo: _R.flag(eleve['exAequo']),
        classes: _R.intOr(eleve['classes'], 0),
        mention: ResultsMention.fromWire(eleve['mention']),
        ecartClasse: _R.number(eleve['ecartClasse']),
        evolution: _evolution(eleve['evolution']),
      ),
      progression: [
        for (final item in _R.list(json['progression']))
          () {
            final p = _R.map(item);
            return ClassResultsProgressPoint(
              cibleKey: _R.text(p['cibleKey']),
              code: _R.textOrNull(p['code']) ?? '',
              statut: ResultsStatut.fromWire(p['statut']),
              pourcentage: _R.number(p['pourcentage']),
              moyenneClasse: _R.number(p['moyenneClasse']),
              place: _R.intOrNull(p['place']),
              classes: _R.intOr(p['classes'], 0),
            );
          }(),
      ],
      cours: [
        for (final item in _R.list(json['cours']))
          () {
            final c = _R.map(item);
            return ClassResultsSheetCourse(
              ligneBaremeId: _R.text(c['ligneBaremeId']),
              libelle: _R.textOrNull(c['libelle']) ?? '',
              libelleCourt: _R.textOrNull(c['libelleCourt']) ?? '',
              partie: _R.textOrNull(c['partie']),
              colonnes: {
                for (final e in (_R.mapOrNull(c['colonnes']) ?? {}).entries)
                  e.key: _score(e.value),
              },
              pourcentage: _R.number(c['pourcentage']),
              moyenneClasse: _R.number(c['moyenneClasse']),
            );
          }(),
      ],
      bulletinScelle: _R.flag(bulletin['scelle']),
      bulletinId: _R.textOrNull(bulletin['bulletinId']),
    );
  }

  static ClassResultsColumn _column(Object? raw) {
    final json = _R.map(raw);
    return ClassResultsColumn(
      cle: _R.text(json['cle']),
      type: ClassResultsColumnType.fromWire(json['type']),
      code: _R.textOrNull(json['code']) ?? '',
      libelle: _R.textOrNull(json['libelle']) ?? '',
      statut: ResultsStatut.fromWire(json['statut']),
      fige: _R.flag(json['fige']),
      saisis: _R.intOrNull(json['saisis']),
      total: _R.intOrNull(json['total']),
    );
  }

  static ClassResultsCourse _course(Object? raw) {
    final json = _R.map(raw);
    return ClassResultsCourse(
      ligneBaremeId: _R.text(json['ligneBaremeId']),
      libelle: _R.textOrNull(json['libelle']) ?? '',
      libelleCourt:
          _R.textOrNull(json['libelleCourt']) ??
          _R.textOrNull(json['libelle']) ??
          '',
      partie: _R.textOrNull(json['partie']),
      max: _R.number(json['max']),
      moyenneClasse: _R.number(json['moyenneClasse']),
      sousLaMoitie: _R.intOr(json['sousLaMoitie'], 0),
      brancheId: _R.textOrNull(json['brancheId']),
      enseignant: _R.textOrNull(_R.mapOrNull(json['enseignant'])?['nom']),
      tauxReussite: _R.number(json['tauxReussite']),
      elevesNotes: _R.intOr(json['elevesNotes'], 0),
      moyenneNiveau: _R.number(json['moyenneNiveau']),
      ecartNiveau: _R.number(json['ecartNiveau']),
    );
  }

  static ClassResultsLevelClass _levelClass(Object? raw) {
    final json = _R.map(raw);
    return ClassResultsLevelClass(
      classroomId: _R.text(json['classroomId']),
      classe: _R.textOrNull(json['classe']) ?? '',
      moyenne: _R.number(json['moyenne']),
      elevesClasses: _R.intOr(json['elevesClasses'], 0),
      effectif: _R.intOr(json['effectif'], 0),
      provisoire: json['provisoire'] is bool
          ? json['provisoire'] as bool
          : null,
    );
  }

  static ClassResultsStep _step(Object? raw) {
    final json = _R.map(raw);
    return ClassResultsStep(
      cibleKey: _R.text(json['cibleKey']),
      code: _R.textOrNull(json['code']) ?? '',
      statut: ResultsStatut.fromWire(json['statut']),
    );
  }

  static ClassResultsStudent _student(Object? raw) {
    final json = _R.map(raw);
    return ClassResultsStudent(
      identite: _H.identity(json),
      nonClasse: _R.flag(json['nonClasse']),
      pourcentage: _R.number(json['pourcentage']),
      place: _R.intOrNull(json['place']),
      exAequo: _R.flag(json['exAequo']),
      mention: ResultsMention.fromWire(json['mention']),
      colonnes: {
        for (final e in (_R.mapOrNull(json['colonnes']) ?? {}).entries)
          e.key: _R.number(e.value),
      },
      evolution: _evolution(json['evolution']),
      parcours: [for (final p in _R.list(json['parcours'])) _R.number(p)],
      parCours: {
        for (final e in (_R.mapOrNull(json['parCours']) ?? {}).entries)
          e.key: ?_R.number(e.value),
      },
    );
  }

  static ClassResultsEvolution? _evolution(Object? raw) {
    final json = _R.mapOrNull(raw);
    if (json == null) return null;
    return ClassResultsEvolution(
      placePrecedente: _R.intOrNull(json['placePrecedente']),
      pourcentagePrecedent: _R.number(json['pourcentagePrecedent']),
      deltaPts: _R.number(json['deltaPts']),
      deltaPlaces: _R.intOrNull(json['deltaPlaces']),
    );
  }

  static ClassResultsScore? _score(Object? raw) {
    final json = _R.mapOrNull(raw);
    if (json == null) return null;
    final obtenu = _R.number(json['obtenu']);
    final max = _R.number(json['max']);
    if (obtenu == null || max == null) return null;
    return ClassResultsScore(obtenu: obtenu, max: max);
  }
}
