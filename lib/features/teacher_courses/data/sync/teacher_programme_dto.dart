import 'package:school_app_flutter/core/helpers/json_fields.dart';
import 'package:school_app_flutter/core/offline/keyset_page.dart';

/// Tous les programmes de l'enseignant pour l'année. Ils remplacent les
/// siens : une forme illisible lève, sinon elle viderait la tablette.
class TeacherProgrammesDto {
  final List<TeacherProgrammeDto> programmes;

  const TeacherProgrammesDto(this.programmes);

  factory TeacherProgrammesDto.fromJson(Map<String, dynamic> json) {
    final raw = json['programmes'];
    if (raw is! List) throw const FormatException('Programmes illisibles');
    return TeacherProgrammesDto([
      for (final p in raw) TeacherProgrammeDto.parse(p),
    ]);
  }
}

class TeacherProgrammeDto {
  final String id;
  final String matiere;
  final String schoolLevelId;
  final String academicYearId;

  /// `[{ligneBaremeId, nom}]`, rangés tels quels.
  final List<Map<String, Object?>> sousBranches;
  final List<String> coursIds;

  /// `{le, par, message}`.
  final Map<String, Object?>? dernierChangement;
  final List<ProgrammeChapitreDto> chapitres;

  const TeacherProgrammeDto({
    required this.id,
    required this.matiere,
    required this.schoolLevelId,
    required this.academicYearId,
    required this.sousBranches,
    required this.coursIds,
    required this.dernierChangement,
    required this.chapitres,
  });

  static TeacherProgrammeDto parse(Object? raw) {
    if (raw is! Map) throw const FormatException('Programme illisible');
    final chapitres = raw['chapitres'];
    final changement = raw['dernierChangement'];
    final le = changement is Map ? changement.instant('le') : null;
    return TeacherProgrammeDto(
      id: _required(raw, 'id'),
      matiere: _required(raw, 'matiere'),
      schoolLevelId: _required(raw, 'schoolLevelId'),
      academicYearId: _required(raw, 'academicYearId'),
      sousBranches: [
        for (final b in _maps(raw['sousBranches']))
          {
            'ligneBaremeId': _required(b, 'ligneBaremeId'),
            'nom': b.text('nom') ?? '',
          },
      ],
      coursIds: raw.texts('coursIds'),
      dernierChangement: le == null || changement is! Map
          ? null
          : {
              'le': le,
              'par': changement.text('par'),
              'message': changement.text('message'),
            },
      chapitres: [
        if (chapitres is List)
          for (final c in chapitres) ProgrammeChapitreDto.parse(c),
      ],
    );
  }
}

/// Un chapitre commun, du flux ou rendu par l'accusé d'un envoi.
class ProgrammeChapitreDto {
  final String id;

  /// Servi dans l'accusé seulement ; dans le flux, le programme le porte.
  final String? programmeId;
  final String ligneBaremeId;
  final int ordre;
  final String titre;
  final String? sousPeriodeId;
  final bool deLEcole;
  final String? auteurId;
  final String? auteurNom;
  final String? clientUpdatedAt;

  /// `[{coursId, chapitreId}]`.
  final List<Map<String, Object?>> exemplaires;

  /// `[{id, titre, objectif, code}]`, dans l'ordre.
  final List<Map<String, Object?>> lecons;

  const ProgrammeChapitreDto({
    required this.id,
    required this.programmeId,
    required this.ligneBaremeId,
    required this.ordre,
    required this.titre,
    required this.sousPeriodeId,
    required this.deLEcole,
    required this.auteurId,
    required this.auteurNom,
    required this.clientUpdatedAt,
    required this.exemplaires,
    required this.lecons,
  });

  static ProgrammeChapitreDto parse(Object? raw) {
    if (raw is! Map) throw const FormatException('Chapitre illisible');
    final auteur = raw['auteur'];
    final lecons = _maps(raw['lecons']).toList()
      ..sort((a, b) => (a.integer('ordre') ?? 0) - (b.integer('ordre') ?? 0));
    return ProgrammeChapitreDto(
      id: _required(raw, 'id'),
      programmeId: raw.text('programmeId'),
      ligneBaremeId: _required(raw, 'ligneBaremeId'),
      ordre: raw.integer('ordre') ?? 0,
      titre: _required(raw, 'titre'),
      sousPeriodeId: raw.text('sousPeriodeId'),
      deLEcole: raw.text('origine') == 'ECOLE',
      auteurId: auteur is Map ? auteur.text('id') : null,
      auteurNom: auteur is Map ? auteur.text('nom') : null,
      clientUpdatedAt: raw.instant('clientUpdatedAt'),
      exemplaires: [
        for (final e in _maps(raw['exemplaires']))
          {
            'coursId': _required(e, 'coursId'),
            'chapitreId': _required(e, 'chapitreId'),
          },
      ],
      lecons: [
        for (final l in lecons)
          {
            'id': _required(l, 'id'),
            'titre': _required(l, 'titre'),
            'objectif': l.text('objectif'),
            'code': l.text('code'),
          },
      ],
    );
  }
}

/// Le suivi d'une leçon pour un cours.
class LeconSuiviDto {
  final String id;
  final String coursId;
  final String leconId;
  final bool faiteAvantV2;
  final bool nonTraitee;
  final String? motif;
  final String? marqueeLe;
  final String? decision;
  final String? decisionMessage;
  final String? decisionPar;
  final String? decisionLe;
  final String? clientUpdatedAt;
  final String? serverUpdatedAt;

  const LeconSuiviDto({
    required this.id,
    required this.coursId,
    required this.leconId,
    required this.faiteAvantV2,
    required this.nonTraitee,
    required this.motif,
    required this.marqueeLe,
    required this.decision,
    required this.decisionMessage,
    required this.decisionPar,
    required this.decisionLe,
    required this.clientUpdatedAt,
    required this.serverUpdatedAt,
  });

  static LeconSuiviDto? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = raw.text('id');
    final coursId = raw.text('coursId');
    final leconId = raw.text('leconId');
    if (id == null || coursId == null || leconId == null) return null;
    return LeconSuiviDto(
      id: id,
      coursId: coursId,
      leconId: leconId,
      faiteAvantV2: raw.flag('faiteAvantV2') ?? false,
      nonTraitee: raw.flag('nonTraitee') ?? false,
      motif: raw.text('motif'),
      marqueeLe: raw.instant('marqueeLe'),
      decision: raw.text('decision'),
      decisionMessage: raw.text('decisionMessage'),
      decisionPar: raw.text('decisionPar'),
      decisionLe: raw.instant('decisionLe'),
      clientUpdatedAt: raw.instant('clientUpdatedAt'),
      serverUpdatedAt: raw.instant('serverUpdatedAt'),
    );
  }
}

class LeconSuiviPageDto extends ParsedKeysetPage<LeconSuiviDto> {
  const LeconSuiviPageDto({required super.items, required super.page});

  factory LeconSuiviPageDto.fromJson(Map<String, dynamic> json) {
    final parsed = ParsedKeysetPage.fromJson(json, LeconSuiviDto.tryParse);
    return LeconSuiviPageDto(items: parsed.items, page: parsed.page);
  }
}

/// Un objectif coché (ou décoché) pour un cours ; [chapitreId] est le chapitre
/// commun.
class ObjectifAtteintDto {
  final String id;
  final String coursId;
  final String chapitreId;
  final String objectifId;
  final bool atteint;
  final String? clientUpdatedAt;
  final String? serverUpdatedAt;

  const ObjectifAtteintDto({
    required this.id,
    required this.coursId,
    required this.chapitreId,
    required this.objectifId,
    required this.atteint,
    required this.clientUpdatedAt,
    required this.serverUpdatedAt,
  });

  static ObjectifAtteintDto? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = raw.text('id');
    final coursId = raw.text('coursId');
    final chapitreId = raw.text('chapitreId');
    final objectifId = raw.text('objectifId');
    if (id == null ||
        coursId == null ||
        chapitreId == null ||
        objectifId == null) {
      return null;
    }
    return ObjectifAtteintDto(
      id: id,
      coursId: coursId,
      chapitreId: chapitreId,
      objectifId: objectifId,
      atteint: raw.flag('atteint') ?? false,
      clientUpdatedAt: raw.instant('clientUpdatedAt'),
      serverUpdatedAt: raw.instant('serverUpdatedAt'),
    );
  }
}

class ObjectifAtteintPageDto extends ParsedKeysetPage<ObjectifAtteintDto> {
  const ObjectifAtteintPageDto({required super.items, required super.page});

  factory ObjectifAtteintPageDto.fromJson(Map<String, dynamic> json) {
    final parsed = ParsedKeysetPage.fromJson(json, ObjectifAtteintDto.tryParse);
    return ObjectifAtteintPageDto(items: parsed.items, page: parsed.page);
  }
}

/// La préparation d'un chapitre commun.
class PreparationDto {
  final String chapitreId;

  /// `[{id, texte}]`.
  final List<Map<String, Object?>> objectifs;
  final List<String> strategies;
  final String? clientUpdatedAt;
  final String? serverUpdatedAt;

  const PreparationDto({
    required this.chapitreId,
    required this.objectifs,
    required this.strategies,
    required this.clientUpdatedAt,
    required this.serverUpdatedAt,
  });

  static PreparationDto? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final chapitreId = raw.text('chapitreId');
    if (chapitreId == null) return null;
    return PreparationDto(
      chapitreId: chapitreId,
      objectifs: [
        for (final o in _maps(raw['objectifs']))
          if (o.text('id') case final id?)
            {'id': id, 'texte': o.text('texte') ?? ''},
      ],
      strategies: raw.texts('strategies'),
      clientUpdatedAt: raw.instant('clientUpdatedAt'),
      serverUpdatedAt: raw.instant('serverUpdatedAt'),
    );
  }
}

class PreparationPageDto extends ParsedKeysetPage<PreparationDto> {
  const PreparationPageDto({required super.items, required super.page});

  factory PreparationPageDto.fromJson(Map<String, dynamic> json) {
    final parsed = ParsedKeysetPage.fromJson(json, PreparationDto.tryParse);
    return PreparationPageDto(items: parsed.items, page: parsed.page);
  }
}

/// Le contenu rédigé d'une leçon, blocs rangés tels que le serveur les rend.
class LeconVersionDto {
  final String leconId;
  final List<Map<String, Object?>> blocs;
  final String? clientUpdatedAt;
  final String? serverUpdatedAt;

  const LeconVersionDto({
    required this.leconId,
    required this.blocs,
    required this.clientUpdatedAt,
    required this.serverUpdatedAt,
  });

  static LeconVersionDto? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final leconId = raw.text('leconId');
    if (leconId == null) return null;
    return LeconVersionDto(
      leconId: leconId,
      blocs: [
        for (final b in _maps(raw['blocs'])) Map<String, Object?>.from(b),
      ],
      clientUpdatedAt: raw.instant('clientUpdatedAt'),
      serverUpdatedAt: raw.instant('serverUpdatedAt'),
    );
  }
}

class LeconVersionPageDto extends ParsedKeysetPage<LeconVersionDto> {
  const LeconVersionPageDto({required super.items, required super.page});

  factory LeconVersionPageDto.fromJson(Map<String, dynamic> json) {
    final parsed = ParsedKeysetPage.fromJson(json, LeconVersionDto.tryParse);
    return LeconVersionPageDto(items: parsed.items, page: parsed.page);
  }
}

Iterable<Map<dynamic, dynamic>> _maps(Object? raw) =>
    raw is List ? raw.whereType<Map<dynamic, dynamic>>() : const [];

String _required(Map<dynamic, dynamic> raw, String key) =>
    raw.text(key) ?? (throw FormatException('Champ $key absent'));
