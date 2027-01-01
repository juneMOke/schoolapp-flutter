import 'package:school_app_flutter/features/class_results/domain/entities/class_results_header.dart';
import 'package:school_app_flutter/features/classes/domain/entities/classroom_member.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_rankings.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_scope.dart';
import 'package:school_app_flutter/features/results_dashboard/data/wire/results_dashboard_wire.dart';
import 'package:school_app_flutter/features/results_dashboard/data/wire/results_wire_read.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_header.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';

typedef _R = ResultsWireRead;

/// Les morceaux communs aux réponses du palmarès v1 : en-tête au périmètre,
/// motifs, cibles offertes, identité et élève classé hors de sa classe.
abstract final class PalmaresScopeWire {
  static PalmaresScopeHeader header(Object? raw) {
    final json = _R.map(raw);
    return PalmaresScopeHeader(
      // Périmètre, cible, frise de statut, chiffres : la forme du tableau de
      // bord, lue par sa propre lecture.
      base: ResultsDashboardWire.header(json),
      academicYearId: _R.textOrNull(json['academicYearId']),
      cibleCode: _R.textOrNull(json['cibleCode']),
      motifs: [for (final item in _R.list(json['motifs'])) ?_scopeMotif(item)],
      classes: _R.intOr(json['classes'], 0),
      classementSur: _rankingScope(json['classementSur']),
    );
  }

  static List<ResultsCibleOption> options(Object? raw) => [
    for (final item in _R.list(raw))
      if (_R.mapOrNull(item) case final json?)
        ResultsCibleOption(
          cibleKey: _R.text(json['cibleKey']),
          code: _R.textOrNull(json['code']),
          libelle: _R.textOrNull(json['libelle']) ?? '',
          statut: ResultsStatut.fromWire(json['statut']),
        ),
  ];

  static List<ResultsMotif> motifs(Object? raw) => [
    for (final item in _R.list(raw)) ?motif(item),
  ];

  /// Un motif au code inconnu est ignoré : le badge suit `provisoire`,
  /// jamais la liste.
  static ResultsMotif? motif(Object? raw) {
    final json = _R.mapOrNull(raw);
    final code = ResultsMotifCode.fromWire(json?['code']);
    if (json == null || code == null) return null;
    return ResultsMotif(
      code: code,
      cibleKey: _R.textOrNull(json['cibleKey']),
      libelle: _R.textOrNull(json['libelle']),
      saisis: _R.intOrNull(json['saisis']),
      total: _R.intOrNull(json['total']),
      nombre: _R.intOrNull(json['nombre']),
    );
  }

  /// Au périmètre, un motif porte les classes qu'il touche (§1.3).
  static ResultsMotif? _scopeMotif(Object? raw) {
    final base = motif(raw);
    if (base == null) return null;
    final classes = [
      for (final item in _R.list(_R.map(raw)['classes']))
        if (_R.mapOrNull(item) case final c?)
          ResultsMotifClass(
            classroomId: _R.textOrNull(c['classroomId']) ?? '',
            classe: _R.textOrNull(c['classe']) ?? '',
            saisis: _R.intOrNull(c['saisis']),
            total: _R.intOrNull(c['total']),
          ),
    ];
    // Le serveur ne compte les cours que classe par classe : pour une seule
    // classe, ses comptes sont ceux du motif.
    final only = classes.length == 1 ? classes.first : null;
    return ResultsMotif(
      code: base.code,
      cibleKey: base.cibleKey,
      libelle: base.libelle,
      saisis: base.saisis ?? only?.saisis,
      total: base.total ?? only?.total,
      nombre: base.nombre,
      classes: classes,
    );
  }

  static PalmaresRankingScope? _rankingScope(Object? raw) {
    final json = _R.mapOrNull(raw);
    final scope = ResultsScope.fromWire(json?['scope']);
    if (json == null || scope == null) return null;
    return PalmaresRankingScope(
      scope: scope,
      id: _R.textOrNull(json['id']),
      libelle: _R.textOrNull(json['libelle']) ?? '',
    );
  }

  /// Un sexe inconnu ne fait pas tomber la ligne : il reste vide.
  static ClassResultsIdentity identity(Map<String, dynamic> json) {
    ClassroomMemberGender? genre;
    final raw = _R.textOrNull(json['genre']);
    if (raw != null) {
      try {
        genre = ClassroomMemberGender.fromApiValue(raw);
      } on FormatException {
        genre = null;
      }
    }
    return ClassResultsIdentity(
      studentId: _R.text(json['studentId']),
      nom: _R.textOrNull(json['nom']) ?? '',
      postnom: _R.textOrNull(json['postnom']),
      prenom: _R.textOrNull(json['prenom']),
      genre: genre,
    );
  }

  /// Une ligne sans `studentId` est sautée : rien à afficher de fiable.
  static PalmaresRankedStudent? ranked(Object? raw) {
    final json = _R.mapOrNull(raw);
    if (json == null || _R.textOrNull(json['studentId']) == null) return null;
    return PalmaresRankedStudent(
      eleve: identity(json),
      classroomId: _R.textOrNull(json['classroomId']),
      classe: _R.textOrNull(json['classe']),
      levelId: _R.textOrNull(json['levelId']),
      niveau: _R.textOrNull(json['niveau']),
      place: _R.intOrNull(json['place']),
      exAequo: _R.flag(json['exAequo']),
      total: decimal(json['total']),
      max: decimal(json['max']),
      pourcentage: decimal(json['pourcentage']),
      mention: ResultsMention.fromWire(json['mention']),
    );
  }

  /// Les décimaux arrivent en nombre ou en chaîne (« 63.40 »), comme sur la
  /// route historique du palmarès.
  static double? decimal(Object? raw) => switch (raw) {
    final num n => n.toDouble(),
    final String s => double.tryParse(s),
    _ => null,
  };

  static List<PalmaresRankedStudent> rankedList(Object? raw) => [
    for (final item in _R.list(raw)) ?ranked(item),
  ];
}
