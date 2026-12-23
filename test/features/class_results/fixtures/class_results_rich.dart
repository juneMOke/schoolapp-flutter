import 'package:school_app_flutter/features/class_results/data/wire/class_results_wire.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_sheet.dart';

/// La 7e A de la maquette (spec §4.4) : 10 classés et un non classé, le
/// 2ème trimestre provisoire (examen 5/8), huit cours.
const classroomId = '11111111-1111-4111-8111-111111111111';
const otherClassroomId = '22222222-2222-4222-8222-222222222222';
const t2 = 'TRIMESTER:PERIODE:2';

String studentIdOf(int i) =>
    '00000000-0000-4000-8000-${i.toString().padLeft(12, '0')}';

const _people = [
  ('TSHALA', 'KASONGO', 'Sarah', 'FEMALE', 80.4, 'GRANDE_DISTINCTION'),
  ('MBAYA', 'NUMBI', 'Emmanuel', 'MALE', 74.05, 'DISTINCTION'),
  ('BUKASA', 'NUMBI', 'Déborah', 'FEMALE', 70.0, 'DISTINCTION'),
  ('TSHIMANGA', 'MWAMBA', 'Dorcas', 'FEMALE', 59.2, 'PASSABLE'),
  ('ILUNGA', 'MUKEBA', 'Patrick', 'MALE', 55.0, 'PASSABLE'),
  ('BUKASA', 'NUMBI', 'Gloria', 'FEMALE', 51.0, 'PASSABLE'),
  ('MUKENDI', 'KABEYA', 'Rebecca', 'FEMALE', 49.0, null),
  ('MUJINGA', 'ILUNGA', 'Emmanuel', 'MALE', 48.0, null),
  ('TSHALA', 'MUKEBA', 'Christian', 'MALE', 44.0, null),
  ('KALONJI', 'NUMBI', 'Moïse', 'MALE', 41.0, null),
];

const _courses = [
  (
    'lb-math',
    'Mathématiques',
    'Math.',
    'Mathématiques, Sciences & Technologie',
  ),
  ('lb-fra', 'Français', 'Franç.', 'Langues'),
  ('lb-sci', 'Sciences', 'Sciences', 'Mathématiques, Sciences & Technologie'),
  ('lb-ang', 'Anglais', 'Anglais', 'Langues'),
  ('lb-his', 'Histoire', 'Hist.', 'Univers social & environnement'),
  ('lb-geo', 'Géographie', 'Géo.', 'Univers social & environnement'),
  ('lb-civ', 'Éducation civique', 'Civ.', 'Univers social & environnement'),
  ('lb-eps', 'Éducation physique', 'EPS', 'Développement personnel'),
];

Map<String, dynamic> _case(String key, String code, String statut, double? m) =>
    {
      'cibleKey': key,
      'code': code,
      'libelle': '$code période',
      'statut': statut,
      'moyenne': m,
      'tauxReussite': m == null ? null : 60.0,
      'selectionnable': statut != 'A_VENIR',
    };

Map<String, dynamic> richClassResultsJson({
  String cible = t2,
  bool vide = false,
  int effectif = 11,
}) {
  final students = <Map<String, dynamic>>[
    for (final (i, p) in _people.indexed)
      if (i < effectif)
        {
          'studentId': studentIdOf(i + 1),
          'nom': p.$1,
          'postnom': p.$2,
          'prenom': p.$3,
          'genre': p.$4,
          'nonClasse': false,
          'pourcentage': p.$5,
          'place': i + 1,
          'exAequo': false,
          'mention': p.$6,
          'colonnes': {
            'TRIMESTER:SOUS_PERIODE:3': p.$5 + 2,
            'TRIMESTER:SOUS_PERIODE:4': p.$5 - 3,
            'TRIMESTER:EXAMEN:2': p.$5,
          },
          'evolution': {
            'placePrecedente': i + 1 + (i == 6 ? 1 : 0),
            'pourcentagePrecedent': p.$5 - 2,
            'deltaPts': i == 1 ? 5.0 : (i == 9 ? -1.0 : 0.5),
            'deltaPlaces': i == 6 ? 1 : (i == 7 ? -2 : 0),
          },
          'parcours': [p.$5 - 5, p.$5 - 2, p.$5, p.$5 - 1, null, null],
          'parCours': {
            for (final (j, c) in _courses.indexed) c.$1: (p.$5 + j * 3 - 10),
          },
        },
    if (effectif > 10)
      {
        'studentId': studentIdOf(11),
        'nom': 'TSHIMANGA',
        'postnom': 'ILUNGA',
        'prenom': 'Bénédicte',
        'genre': 'FEMALE',
        'nonClasse': true,
        'pourcentage': null,
        'place': null,
        'exAequo': false,
        'mention': null,
        'colonnes': {},
        'evolution': null,
        'parcours': [null, null, null, null, null, null],
        'parCours': {},
      },
  ];
  final ranked = effectif.clamp(0, 10);
  return {
    'entete': {
      'anneeScolaire': '2026-2027',
      'academicYearId': 'y1',
      'classroomId': classroomId,
      'classe': '7e A',
      'levelId': 'l7',
      'niveau': '7ème (CTEB)',
      'cycleId': 'c1',
      'cycle': 'Secondaire',
      'rythme': 'TRIMESTER',
      'cibleKey': cible,
      'cibleCode': 'T2',
      'cibleLibelle': '2ème trimestre',
      'cibleStatut': 'PROVISOIRE',
      'provisoire': true,
      'motifs': [
        {
          'code': 'EXAMEN_INCOMPLET',
          'cibleKey': t2,
          'libelle': 'Examen du 2ème trimestre',
          'saisis': 5,
          'total': 8,
        },
      ],
      'ciblesOffertes': [
        {
          'cibleKey': 'TRIMESTER:PERIODE:1',
          'code': 'T1',
          'libelle': '1er trimestre',
          'statut': 'CLOTUREE',
        },
        {
          'cibleKey': t2,
          'code': 'T2',
          'libelle': '2ème trimestre',
          'statut': 'PROVISOIRE',
        },
        {
          'cibleKey': 'TRIMESTER:SOUS_PERIODE:3',
          'code': 'P3',
          'libelle': '3ème période',
          'statut': 'CLOTUREE',
        },
        {
          'cibleKey': 'TRIMESTER:SOUS_PERIODE:4',
          'code': 'P4',
          'libelle': '4ème période',
          'statut': 'CLOTUREE',
        },
        {
          'cibleKey': 'ANNEE',
          'code': null,
          'libelle': 'Année entière',
          'statut': 'PROVISOIRE',
        },
      ],
      'vide': vide,
      'seuil': 50,
      'effectif': effectif,
      'elevesClasses': ranked,
      'moyenne': vide ? null : 57.12,
      'tauxReussite': vide ? null : 60.0,
      'reussites': 6,
      'echecs': 4,
      'placeNiveau': {
        'place': 2,
        'exAequo': false,
        'classes': 3,
        'moyenneNiveau': 58.0,
      },
      'comparaison': {
        'cibleKey': 'TRIMESTER:PERIODE:1',
        'code': 'T1',
        'libelle': '1er trimestre',
        'moyenneDeltaPts': 2.0,
        'tauxDeltaPts': 5.0,
      },
      'aujourdhui': '2027-04-15',
      'situationAt': '2027-04-15T10:03:00Z',
    },
    'frise': {
      'rythme': 'TRIMESTER',
      'uniteCloture': 'PERIODE',
      'cycles': [],
      'annee': {
        'cibleKey': 'ANNEE',
        'statut': 'PROVISOIRE',
        'moyenne': 56.0,
        'tauxReussite': 60.0,
        'selectionnable': true,
      },
      'groupes': [
        {
          'cibleKey': 'TRIMESTER:PERIODE:1',
          'libelle': '1er trimestre',
          'statut': 'CLOTUREE',
          'moyenne': 55.0,
          'tauxReussite': 50.0,
          'selectionnable': true,
          'cases': [
            _case('TRIMESTER:SOUS_PERIODE:1', 'P1', 'CLOTUREE', 53),
            _case('TRIMESTER:SOUS_PERIODE:2', 'P2', 'CLOTUREE', 56),
          ],
        },
        {
          'cibleKey': t2,
          'libelle': '2ème trimestre',
          'statut': 'PROVISOIRE',
          'moyenne': 57.0,
          'tauxReussite': 60.0,
          'selectionnable': true,
          'cases': [
            _case('TRIMESTER:SOUS_PERIODE:3', 'P3', 'CLOTUREE', 58),
            _case('TRIMESTER:SOUS_PERIODE:4', 'P4', 'CLOTUREE', 58),
          ],
        },
        {
          'cibleKey': 'TRIMESTER:PERIODE:3',
          'libelle': '3ème trimestre',
          'statut': 'EN_COURS',
          'moyenne': 61.0,
          'tauxReussite': 70.0,
          'selectionnable': true,
          'cases': [
            _case('TRIMESTER:SOUS_PERIODE:5', 'P5', 'EN_COURS', 61),
            _case('TRIMESTER:SOUS_PERIODE:6', 'P6', 'A_VENIR', null),
          ],
        },
      ],
    },
    'repartition': [
      for (final (t, min, max, n) in [
        ('<30', 0, 30, 0),
        ('30-39', 30, 40, 0),
        ('40-49', 40, 50, 4),
        ('50-59', 50, 60, 3),
        ('60-69', 60, 70, 0),
        ('70-79', 70, 80, 2),
        ('80+', 80, 100, 1),
      ])
        {
          'tranche': t,
          'min': min,
          'max': max,
          'eleves': n,
          'part': n * 10.0,
          'procheReussite': t == '40-49',
        },
    ],
    'colonnes': [
      {
        'cle': 'TRIMESTER:SOUS_PERIODE:3',
        'type': 'SOUS_PERIODE',
        'code': 'P3',
        'libelle': '3ème période',
        'statut': 'CLOTUREE',
        'fige': true,
      },
      {
        'cle': 'TRIMESTER:SOUS_PERIODE:4',
        'type': 'SOUS_PERIODE',
        'code': 'P4',
        'libelle': '4ème période',
        'statut': 'CLOTUREE',
        'fige': true,
      },
      {
        'cle': 'TRIMESTER:EXAMEN:2',
        'type': 'EXAMEN',
        'code': 'Ex. T2',
        'libelle': 'Examen du 2ème trimestre',
        'statut': 'EN_COURS',
        'fige': false,
        'saisis': 5,
        'total': 8,
      },
    ],
    'cours': [
      for (final (j, c) in _courses.indexed)
        {
          'ligneBaremeId': c.$1,
          'libelle': c.$2,
          'libelleCourt': c.$3,
          'partie': c.$4,
          'max': 40,
          'moyenneClasse': 53.0 + j,
          'sousLaMoitie': j % 4,
          'brancheId': 'br-${c.$1}',
          'enseignant': j == 7
              ? null
              : {'teacherId': 't-$j', 'nom': 'Enseignant $j'},
          'tauxReussite': 100.0 - 10 * (j % 4),
          'elevesNotes': 10,
          'moyenneNiveau': j == 7 ? null : 55.0,
          'ecartNiveau': j == 7 ? null : j - 2.0,
        },
    ],
    'parcours': [
      for (final (k, s) in [
        ('TRIMESTER:SOUS_PERIODE:1', 'CLOTUREE'),
        ('TRIMESTER:SOUS_PERIODE:2', 'CLOTUREE'),
        ('TRIMESTER:SOUS_PERIODE:3', 'CLOTUREE'),
        ('TRIMESTER:SOUS_PERIODE:4', 'CLOTUREE'),
        ('TRIMESTER:SOUS_PERIODE:5', 'EN_COURS'),
        ('TRIMESTER:SOUS_PERIODE:6', 'A_VENIR'),
      ])
        {'cibleKey': k, 'code': 'P${k.split(':').last}', 'statut': s},
    ],
    'eleves': students,
    'classesNiveau': [
      for (final (id, name, m) in [
        (classroomId, '7e A', vide ? null : 57.12),
        (otherClassroomId, '7e B', 61.0),
      ])
        {
          'classroomId': id,
          'classe': name,
          'moyenne': m,
          'elevesClasses': 10,
          'effectif': 11,
          'provisoire': true,
        },
    ],
  };
}

ClassResults richClassResults({bool vide = false, int effectif = 11}) =>
    ClassResultsWire.classResults(
      richClassResultsJson(vide: vide, effectif: effectif),
    );

/// La fiche de l'élève n° [i] (1 = première), sur le 2ème trimestre.
/// [studentId] : un élève d'une autre classe, sous ces mêmes chiffres.
ClassResultsSheet richSheet(
  int i, {
  bool nonClasse = false,
  String? studentId,
}) {
  final page = richClassResultsJson();
  final student = (page['eleves'] as List)[i - 1] as Map<String, dynamic>;
  return ClassResultsWire.sheet({
    'entete': page['entete'],
    'eleve': {
      ...student,
      'studentId': ?studentId,
      'classes': 10,
      'ecartClasse': nonClasse ? null : 17.0,
      if (nonClasse) ...{'nonClasse': true, 'pourcentage': null, 'place': null},
    },
    'progression': [
      for (final (k, code, statut, pct) in [
        ('TRIMESTER:SOUS_PERIODE:1', 'P1', 'CLOTUREE', 65.0),
        ('TRIMESTER:SOUS_PERIODE:2', 'P2', 'CLOTUREE', 68.0),
        ('TRIMESTER:SOUS_PERIODE:3', 'P3', 'CLOTUREE', 74.0),
        ('TRIMESTER:SOUS_PERIODE:4', 'P4', 'CLOTUREE', 74.0),
        ('TRIMESTER:SOUS_PERIODE:5', 'P5', 'EN_COURS', 82.0),
        ('TRIMESTER:SOUS_PERIODE:6', 'P6', 'A_VENIR', null),
      ])
        {
          'cibleKey': k,
          'code': code,
          'statut': statut,
          'pourcentage': pct,
          'moyenneClasse': pct == null ? null : 57.0,
          'place': pct == null ? null : 2,
          'classes': 10,
        },
    ],
    'cours': [
      for (final (j, c) in _courses.indexed)
        {
          'ligneBaremeId': c.$1,
          'libelle': c.$2,
          'libelleCourt': c.$3,
          'partie': c.$4,
          'colonnes': {
            'TRIMESTER:SOUS_PERIODE:3': {'obtenu': 15, 'max': 20},
            'TRIMESTER:SOUS_PERIODE:4': {'obtenu': 18 - j, 'max': 20},
            'TRIMESTER:EXAMEN:2': j > 4 ? null : {'obtenu': 28, 'max': 40},
          },
          'pourcentage': 60.0 + j * 4,
          'moyenneClasse': 53.0 + j,
        },
    ],
    'bulletin': {'scelle': false, 'bulletinId': null},
  });
}
