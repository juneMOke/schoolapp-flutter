import 'package:school_app_flutter/features/class_results/data/wire/class_results_wire.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_header.dart';
import 'package:school_app_flutter/features/palmares/data/palmares_scope_wire.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_proclamation.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_rankings.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_scope.dart';
import 'package:school_app_flutter/features/results_dashboard/data/wire/results_dashboard_wire.dart';
import 'package:school_app_flutter/features/results_dashboard/data/wire/results_wire_read.dart';

typedef _R = ResultsWireRead;
typedef _S = PalmaresScopeWire;

/// La lecture des trois routes au périmètre du palmarès v1 : proclamation
/// (§2), branches (§4) et meilleurs élèves (§5). Lève [FormatException] sur
/// un en-tête illisible ; une ligne sans élève est sautée.
abstract final class PalmaresV1Wire {
  static PalmaresProclamation proclamation(Object? raw) {
    final json = _R.map(raw);
    return PalmaresProclamation(
      entete: _S.header(json['entete']),
      frises: [
        for (final f in _R.list(json['frises'])) ResultsDashboardWire.frise(f),
      ],
      blocs: [for (final b in _R.list(json['blocs'])) ?_block(b)],
      classesNiveau: [
        for (final c in _R.list(json['classesNiveau']))
          if (_R.textOrNull(_R.mapOrNull(c)?['classroomId']) != null)
            ClassResultsWire.levelClass(c),
      ],
    );
  }

  static PalmaresBranches branches(Object? raw) {
    final json = _R.map(raw);
    return PalmaresBranches(
      entete: _S.header(json['entete']),
      grilles: [
        for (final item in _R.list(json['grilles']))
          if (_R.mapOrNull(item) case final g?)
            PalmaresBranchGrid(
              classes: [
                for (final c in _R.list(g['classes']))
                  if (_R.mapOrNull(c) case final m?)
                    (
                      classroomId: _R.textOrNull(m['classroomId']) ?? '',
                      classe: _R.textOrNull(m['classe']) ?? '',
                    ),
              ],
              branches: [for (final b in _R.list(g['branches'])) ?_branch(b)],
            ),
      ],
    );
  }

  static PalmaresLeaders leaders(Object? raw) {
    final json = _R.map(raw);
    return PalmaresLeaders(
      entete: _S.header(json['entete']),
      principale: _S.rankedList(json['principale']),
      parCycle: [
        for (final item in _R.list(json['parCycle']))
          ?_group(item, idKey: 'cycleId'),
      ],
      parNiveau: [
        for (final item in _R.list(json['parNiveau']))
          ?_group(item, idKey: 'levelId'),
      ],
    );
  }

  static PalmaresClassBlock? _block(Object? raw) {
    final json = _R.mapOrNull(raw);
    final id = _R.textOrNull(json?['classroomId']);
    if (json == null || id == null) return null;
    return PalmaresClassBlock(
      classroomId: id,
      classe: _R.textOrNull(json['classe']) ?? '',
      levelId: _R.textOrNull(json['levelId']),
      niveau: _R.textOrNull(json['niveau']),
      cycleId: _R.textOrNull(json['cycleId']),
      cycle: _R.textOrNull(json['cycle']),
      provisoire: _R.flag(json['provisoire']),
      motifs: _S.motifs(json['motifs']),
      effectif: _R.intOr(json['effectif'], 0),
      elevesClasses: _R.intOr(json['elevesClasses'], 0),
      nonClasses: _R.intOr(json['nonClasses'], 0),
      moyenneClasse: _S.decimal(json['moyenneClasse']),
      reussites: _R.intOr(json['reussites'], 0),
      vide: _R.flag(json['vide']),
      eleves: [for (final e in _R.list(json['eleves'])) ?_line(e)],
    );
  }

  static PalmaresLine? _line(Object? raw) {
    final json = _R.mapOrNull(raw);
    if (json == null || _R.textOrNull(json['studentId']) == null) return null;
    final nonClasse = _R.flag(json['nonClasse']);
    // Non classé : rien ne se montre, même si le serveur envoyait un chiffre.
    return PalmaresLine(
      eleve: _S.identity(json),
      nonClasse: nonClasse,
      place: nonClasse ? null : _R.intOrNull(json['place']),
      exAequo: !nonClasse && _R.flag(json['exAequo']),
      pourcentage: nonClasse ? null : _S.decimal(json['pourcentage']),
      mention: nonClasse ? null : ResultsMention.fromWire(json['mention']),
      decision: nonClasse ? null : PalmaresDecision.fromWire(json['decision']),
    );
  }

  static PalmaresBranchStat? _branch(Object? raw) {
    final json = _R.mapOrNull(raw);
    final id = _R.textOrNull(json?['ligneBaremeId']);
    if (json == null || id == null) return null;
    return PalmaresBranchStat(
      ligneBaremeId: id,
      libelle: _R.textOrNull(json['libelle']) ?? '',
      partie: _R.textOrNull(json['partie']),
      ordre: _R.intOr(json['ordre'], 0),
      max: _S.decimal(json['max']),
      eleves: _R.intOr(json['eleves'], 0),
      moyenne: _S.decimal(json['moyenne']),
      sousLaMoitie: _R.intOr(json['sousLaMoitie'], 0),
      laureats: _S.rankedList(json['laureats']),
      classement: _S.rankedList(json['classement']),
    );
  }

  static PalmaresLeaderGroup? _group(Object? raw, {required String idKey}) {
    final json = _R.mapOrNull(raw);
    if (json == null) return null;
    return PalmaresLeaderGroup(
      id: _R.textOrNull(json[idKey]) ?? '',
      libelle: _R.textOrNull(json['libelle']) ?? '',
      cycleId: _R.textOrNull(json['cycleId']),
      eleves: _S.rankedList(json['eleves']),
    );
  }
}
