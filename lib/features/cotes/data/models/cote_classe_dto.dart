import 'package:school_app_flutter/core/helpers/epoch_iso_helper.dart';
import 'package:school_app_flutter/features/academics/data/models/notation/intitule_colonne_json.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_cell.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/unite_bulletin.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/intitule_colonne.dart';
import 'package:school_app_flutter/features/resultats/domain/entities/decoupage.dart';

/// Une cellule rendue par le chargement. [colonneId] est l'id que le fil porte
/// dans le seul champ de sa [nature] : sous-période, période de l'examen, ou
/// éval d'étape.
class CoteCelluleDto {
  final String studentId;
  final String coursId;
  final String colonneId;
  final CoteNature nature;

  bool get examen => nature == CoteNature.examen;
  final double? cote;
  final CoteStatut? statut;
  final bool verifiee;
  final double? calculee;
  final CoteStatut? statutCalcule;
  final int? updatedAtMs;

  const CoteCelluleDto({
    required this.studentId,
    required this.coursId,
    required this.colonneId,
    required this.nature,
    this.cote,
    this.statut,
    this.verifiee = false,
    this.calculee,
    this.statutCalcule,
    this.updatedAtMs,
  });

  /// `null` si la ligne est inutilisable : elle est sautée, sans faire échouer
  /// le chargement d'une classe entière.
  static CoteCelluleDto? tryParse(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    final studentId = raw['studentId'];
    final coursId = raw['coursId'];
    final colonne = CoteNature.fromWire(raw);
    if (studentId is! String || coursId is! String || colonne == null) {
      return null;
    }
    final cote = raw['cote'];
    final calculee = raw['calculee'];
    return CoteCelluleDto(
      studentId: studentId,
      coursId: coursId,
      colonneId: colonne.colonneId,
      nature: colonne.nature,
      cote: cote is num ? cote.toDouble() : null,
      statut: CoteStatut.tryParse(raw['statut']),
      verifiee: raw['verifiee'] == true,
      calculee: calculee is num ? calculee.toDouble() : null,
      statutCalcule: CoteStatut.tryParse(raw['statutCalcule']),
      updatedAtMs: EpochIsoHelper.tryToEpochMs(raw['updatedAt']),
    );
  }
}

/// La réponse de `GET /academics/cotes`. La structure sans ses cellules est
/// gardée brute ([structure]) : c'est elle que le cache rejoue.
class CoteClasseDto {
  final Map<String, dynamic> structure;
  final List<CoteCelluleDto> cellules;

  const CoteClasseDto({required this.structure, required this.cellules});

  /// Lève [FormatException] si la structure est illisible : sans calendrier
  /// fiable, aucune cellule ne se place.
  factory CoteClasseDto.fromJson(Map<String, dynamic> json) {
    final cellules = <CoteCelluleDto>[];
    for (final raw in (json['cellules'] as List<dynamic>?) ?? const []) {
      final cellule = CoteCelluleDto.tryParse(raw);
      if (cellule != null) cellules.add(cellule);
    }
    final structure = {...json}..remove('cellules');
    final dto = CoteClasseDto(structure: structure, cellules: cellules);
    dto.toEntity();
    return dto;
  }

  CoteClasse toEntity() => coteClasseFromStructure(structure);
}

/// La structure d'une classe, du fil ou du cache.
CoteClasse coteClasseFromStructure(Map<String, dynamic> json) {
  final unite = UniteBulletin.fromApi(json['uniteBulletin']);
  final periodes = _list(json['periodes'], _periode);
  return CoteClasse(
    // L'écran se fie à la classe qu'il a demandée, pas à cet écho.
    classroomId: json['classroomId'] as String? ?? '',
    decoupage: DecoupageX.fromApiValue(json['periodType'] as String?),
    unite: unite,
    periodes: unite.parEtape ? etapesAPlat(periodes) : periodes,
    rubriques: _list(json['rubriques'], _rubrique),
    eleves: _list(json['eleves'], _eleve),
  );
}

/// Une classe par étape : le serveur range ses étapes dans des semestres, que
/// l'écran ne montre pas. Chaque étape devient son propre groupe, sous l'id de
/// sa sous-période : la portée « une étape » et ses colonnes en découlent.
/// Les cellules ne connaissent que les sous-périodes et les évals : rien ne
/// se perd. Le groupe en cours est sa première étape ouverte.
List<CotePeriode> etapesAPlat(List<CotePeriode> periodes) {
  final etapes = <CotePeriode>[];
  var ordre = 0;
  for (final periode in periodes) {
    final ouverte = periode.sousPeriodes.where((sp) => !sp.locked).firstOrNull;
    for (final sousPeriode in periode.sousPeriodes) {
      ordre++;
      etapes.add(
        CotePeriode(
          id: sousPeriode.id,
          ordre: ordre,
          // Vide : l'écran nomme l'étape (« Étape 2 ») à défaut d'intitulé.
          libelle: sousPeriode.intitule?.libelle ?? '',
          courant:
              periode.courant &&
              sousPeriode == (ouverte ?? periode.sousPeriodes.first),
          locked:
              sousPeriode.locked && (sousPeriode.evaluation?.locked ?? true),
          sousPeriodes: [sousPeriode],
          examen: const ColonneExamen.absente(),
        ),
      );
    }
  }
  return etapes;
}

List<T> _list<T>(Object? raw, T Function(Map<String, dynamic>) parse) => [
  for (final item in (raw as List<dynamic>?) ?? const [])
    if (item is Map<String, dynamic>) parse(item),
];

String _id(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! String || value.isEmpty) {
    throw FormatException('$key absent');
  }
  return value;
}

int _int(Object? value) => value is num ? value.toInt() : 0;

CotePeriode _periode(Map<String, dynamic> json) => CotePeriode(
  id: _id(json, 'id'),
  ordre: _int(json['ordre']),
  libelle: json['libelle'] as String? ?? '',
  courant: json['courant'] == true,
  locked: json['locked'] == true,
  sousPeriodes: _list(json['sousPeriodes'], _sousPeriode),
  examen: colonneExamenFromJson(json, 'examen'),
  avancementExamen: _avancement(json['examen']),
);

/// `null` si le serveur, plus ancien, ne le dit pas.
CoteAvancement? _avancement(Object? raw) {
  if (raw is! Map<String, dynamic>) return null;
  final statut = ResultsStatut.fromWire(raw['statut']);
  final saisissable = raw['saisissable'];
  if (statut == ResultsStatut.unknown || saisissable is! bool) return null;
  return CoteAvancement(statut: statut, saisissable: saisissable);
}

CoteSousPeriode _sousPeriode(Map<String, dynamic> json) => CoteSousPeriode(
  id: _id(json, 'id'),
  ordre: _int(json['ordre']),
  locked: json['locked'] == true,
  intitule: intituleColonneFromJson(json),
  avancement: _avancement(json),
  evaluation: switch (json['evaluation']) {
    final Map<String, dynamic> eval => CoteEvalEtape(
      id: _id(eval, 'id'),
      locked: eval['locked'] == true,
      intitule: intituleColonneFromJson(eval),
    ),
    _ => null,
  },
);

CoteRubrique _rubrique(Map<String, dynamic> json) => CoteRubrique(
  id: _id(json, 'id'),
  label: json['label'] as String?,
  produitSousTotal: json['produitSousTotal'] == true,
  sousRubriques: _list(json['sousRubriques'], _rubrique),
  cours: _list(json['cours'], _cours),
);

Set<String> _ids(Object? raw) => {
  for (final id in (raw as List<dynamic>?) ?? const [])
    if (id is String) id,
};

CoteCours _cours(Map<String, dynamic> json) => CoteCours(
  coursId: _id(json, 'coursId'),
  branche: json['branche'] as String? ?? '',
  maxJournalier: _int(json['maxJournalier']),
  maxExamen: _int(json['maxExamen']),
  maxEvalSousPeriode: _int(json['maxEvalSousPeriode']),
  sansExamen: _ids(json['sansExamen']),
  arrete: json['arreteLe'] != null,
  epreuvesHorsCalcul: _ids(json['epreuvesHorsCalcul']),
  evalsHorsCalcul: _ids(json['evalsHorsCalcul']),
);

CoteEleve _eleve(Map<String, dynamic> json) => CoteEleve(
  studentId: _id(json, 'studentId'),
  lastName: json['lastName'] as String? ?? '',
  middleName: json['middleName'] as String?,
  firstName: json['firstName'] as String? ?? '',
);
