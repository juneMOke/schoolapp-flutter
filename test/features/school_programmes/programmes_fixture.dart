import 'package:school_app_flutter/features/school_programmes/data/school_programmes_wire.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_overview.dart';
import 'package:school_app_flutter/features/school_programmes/domain/repositories/school_programmes_repository.dart';

/// Les réponses du serveur, telles que le contrat les décrit (§11).
final opToday = DateTime(2027, 1, 12);

const _classes = [
  {'id': 'a', 'nom': '7e CTEB A', 'effectif': 38},
  {'id': 'b', 'nom': '7e CTEB B', 'effectif': 35},
  {'id': 'c', 'nom': '7e CTEB C', 'effectif': 0},
];

Map<String, Object?> _in(
  String classroom, {
  int? vu,
  int? attendu,
  bool late = false,
  bool started = true,
  String? chapter,
  String? lesson,
  String teacher = 'Mme Kashala Ngalula',
}) => {
  'classroomId': classroom,
  'vu': vu,
  'attendu': attendu,
  'enRetard': late,
  'commence': started,
  'leconsFaites': 0,
  'leconsComptees': 10,
  if (chapter != null) 'enCours': {'chapitreId': chapter, 'leconId': lesson},
  'enseignants': [
    {'ligneBaremeId': 'l1', 'id': 't-$teacher', 'nom': teacher},
    {'ligneBaremeId': 'l2', 'id': 't-$teacher', 'nom': teacher},
  ],
};

final _mathsClasses = [
  _in('a', vu: 49, attendu: 55, chapter: 'c3', lesson: 'c3-2'),
  _in('b', vu: 6, attendu: 55, late: true, chapter: 'c3', lesson: 'c3-1'),
  _in(
    'c',
    started: false,
    chapter: 'c1',
    lesson: 'c1-1',
    teacher: 'M. Ilunga Kabeya',
  ),
];

Map<String, Object?> overviewJson() => {
  'asOf': '2027-01-12',
  'schoolLevelId': 'n7',
  'niveaux': [
    {'id': 'n7', 'nom': '7e CTEB'},
    {'id': 'n8', 'nom': '8e CTEB'},
  ],
  'classes': _classes,
  'programmes': [
    {
      'id': 'maths',
      'matiere': 'Mathématiques',
      'domaine': 'Sciences',
      'chapitres': 6,
      'lecons': 24,
      'nonTraiteesAVoir': 1,
      'parClasse': _mathsClasses,
    },
    {
      'id': 'fr',
      'matiere': 'Français',
      'domaine': 'Langues',
      'chapitres': 4,
      'lecons': 13,
      'nonTraiteesAVoir': 0,
      'parClasse': [_in('a', vu: 58, attendu: 55), _in('b', started: false)],
    },
    {
      'id': 'ecm',
      'matiere': 'Éducation civique et morale',
      'domaine': 'Univers social',
      'chapitres': 0,
      'lecons': 0,
      'nonTraiteesAVoir': 0,
      'parClasse': const <Object>[],
    },
  ],
};

Map<String, Object?> chapterJson(
  String id,
  int order,
  String title,
  String? period, {
  int lessons = 4,
  List<String> started = const [],
  String state = 'A_VENIR',
  bool teacher = false,
}) => {
  'id': id,
  'ligneBaremeId': 'l1',
  'ordre': order,
  'titre': title,
  'sousPeriodeId': period,
  'origine': teacher ? 'ENSEIGNANT' : 'ECOLE',
  'auteur': teacher ? {'id': 't1', 'nom': 'M. Ilunga Kabeya'} : null,
  'exemplaires': 0,
  'commenceEn': started,
  'etats': [
    for (final c in ['a', 'b', if (!teacher) 'c'])
      {'classroomId': c, 'etat': started.contains(c) ? state : 'A_VENIR'},
  ],
  'lecons': [
    for (var i = 1; i <= lessons; i++)
      {
        'id': '$id-$i',
        'ordre': i,
        'titre': 'Leçon $i de $title',
        'objectif': i == 1 ? 'Comprendre la notion' : null,
        'code': 'MM$order.$i',
        'etats': [
          for (final c in started)
            {
              'classroomId': c,
              'etat': state == 'TERMINE' || i == 1
                  ? 'FAITE'
                  : i == 2
                  ? 'EN_COURS'
                  : i == 3
                  ? 'NON_TRAITEE'
                  : 'A_VENIR',
              'motif': i == 3 ? 'manque de temps' : null,
            },
        ],
      },
  ],
};

/// Trois périodes : la première clôturée, deux chapitres terminés, un en
/// cours, trois libres dont celui d'un enseignant.
Map<String, Object?> detailJson({
  List<Map<String, Object?>>? chapters,
  bool changed = true,
}) => {
  'id': 'maths',
  'matiere': 'Mathématiques',
  'domaine': 'Sciences',
  'schoolLevelId': 'n7',
  'niveau': '7e CTEB',
  'revision': 4,
  'classes': _classes,
  'nonTraiteesAVoir': 1,
  'parClasse': _mathsClasses,
  'sousBranches': [
    {'ligneBaremeId': 'l1', 'nom': 'Algèbre'},
    {'ligneBaremeId': 'l2', 'nom': 'Géométrie'},
  ],
  if (changed)
    'dernierChangement': {
      'le': '2027-01-10T09:00:00Z',
      'par': 'M. Mbuyi',
      'message': null,
    },
  'periodes': [
    {
      'id': 'p2',
      'ordre': 2,
      'libelle': null,
      'debut': '2026-12-01',
      'fin': '2027-01-31',
      'cloturee': false,
    },
    {
      'id': 'p1',
      'ordre': 1,
      'libelle': null,
      'debut': '2026-09-07',
      'fin': '2026-11-30',
      'cloturee': true,
    },
    {
      'id': 'p3',
      'ordre': 3,
      'libelle': '3ème période',
      'debut': '2027-02-01',
      'fin': '2027-03-31',
      'cloturee': false,
    },
  ],
  'chapitres':
      chapters ??
      [
        chapterJson(
          'c1',
          1,
          'Nombres naturels',
          'p1',
          started: ['a', 'b'],
          state: 'TERMINE',
        ),
        chapterJson(
          'c2',
          2,
          'Droites et angles',
          'p1',
          started: ['a', 'b'],
          state: 'TERMINE',
        ),
        chapterJson(
          'c3',
          3,
          'Fractions',
          'p2',
          started: ['a', 'b'],
          state: 'EN_COURS',
        ),
        chapterJson('c4', 4, 'Proportionnalité', 'p2'),
        chapterJson('c5', 5, 'Triangles et cercle', 'p3'),
        chapterJson('c6', 6, 'Statistique', 'p3', teacher: true),
      ],
};

Map<String, Object?> _untreated(
  String lesson,
  String title,
  String classe,
  String? decision,
) => {
  'leconId': lesson,
  'leconTitre': title,
  'leconRang': 1,
  'chapitreId': 'c2',
  'chapitreTitre': 'Droites et angles',
  'chapitreRang': 2,
  'programmeId': 'maths',
  'matiere': 'Mathématiques',
  'coursId': 'k$classe',
  'classroomId': 'a',
  'classe': classe,
  'enseignant': {'id': 't1', 'nom': 'Mme Kashala Ngalula'},
  'motif': 'Matériel absent',
  'marqueeLe': '2027-01-05T10:00:00Z',
  'decision': decision,
};

Map<String, Object?> untreatedJson() => {
  'aVoir': [
    _untreated('x1', 'Construire des angles', '7e CTEB A', null),
    _untreated('x2', 'La matière et ses états', '7e CTEB B', null),
  ],
  'dejaVues': [
    _untreated('x3', 'Passer d’une base à une autre', '7e CTEB B', 'ACCEPTEE'),
    _untreated('x4', 'Puissances', '7e CTEB A', 'REPRISE_DEMANDEE'),
  ],
};

ProgrammesOverview get opOverview =>
    SchoolProgrammesWire.overview(overviewJson());
ProgrammeDetail get opDetail => SchoolProgrammesWire.detail(detailJson());
UntreatedLessons get opUntreated =>
    SchoolProgrammesWire.untreated(untreatedJson());
