// Réponses d'exemple du palmarès v1, dans la forme du contrat back
// (eteelo-backend/PALMARES_V1_CONTRAT_BACK.md, figé le 10/12/2026) :
// classe 7e A, 2ème trimestre provisoire (examen saisi 5/8), au 15/04/2027.

Map<String, dynamic> _scopeHeader({Map<String, dynamic>? extra}) => {
  'anneeScolaire': '2026-2027',
  'academicYearId': 'y1',
  'scope': 'LEVEL',
  'scopeId': 'l7',
  'scopeLibelle': '7ème (CTEB)',
  'cibleKey': 'TRIMESTER:PERIODE:2',
  'cibleCode': 'T2',
  'cibleLibelle': '2ème trimestre',
  'cibleStatut': 'PROVISOIRE',
  'ciblesOffertes': [
    {
      'cibleKey': 'TRIMESTER:PERIODE:1',
      'code': 'T1',
      'libelle': '1er trimestre',
      'statut': 'CLOTUREE',
    },
    {
      'cibleKey': 'TRIMESTER:PERIODE:2',
      'code': 'T2',
      'libelle': '2ème trimestre',
      'statut': 'PROVISOIRE',
    },
  ],
  'rythmesMixtes': false,
  'provisoire': true,
  'motifs': [
    {
      'code': 'EXAMEN_INCOMPLET',
      'cibleKey': 'TRIMESTER:PERIODE:2',
      'libelle': '2ème trimestre',
      'classes': [
        {'classroomId': 'k7a', 'classe': '7e A', 'saisis': 5, 'total': 8},
      ],
    },
    {
      'code': 'EXAMEN_NON_RENDU',
      'cibleKey': 'TRIMESTER:PERIODE:1',
      'libelle': '1er trimestre',
      'classes': [
        {'classroomId': 'k7b', 'classe': '7e B', 'saisis': 7, 'total': 8},
      ],
    },
  ],
  'vide': false,
  'seuil': 50,
  'classes': 3,
  'effectif': 33,
  'elevesClasses': 31,
  'nonClasses': 2,
  'aujourdhui': '2027-04-15',
  'situationAt': '2027-04-15T09:12:03Z',
  ...?extra,
};

Map<String, dynamic> _student(
  String id,
  String nom,
  String postnom,
  String prenom,
  String genre, {
  bool nonClasse = false,
  int? place,
  bool exAequo = false,
  Object? pourcentage,
  String? mention,
  String? decision,
}) => {
  'studentId': id,
  'nom': nom,
  'postnom': postnom,
  'prenom': prenom,
  'genre': genre,
  'nonClasse': nonClasse,
  'place': place,
  'exAequo': exAequo,
  'pourcentage': pourcentage,
  'mention': mention,
  'decision': decision,
};

Map<String, dynamic> proclamationJson() => {
  'entete': _scopeHeader(),
  'frises': [
    {
      'rythme': 'TRIMESTER',
      'uniteCloture': 'PERIODE',
      'cycles': [
        {'id': 'c1', 'libelle': 'Éducation de base'},
      ],
      'groupes': [
        {
          'cibleKey': 'TRIMESTER:PERIODE:1',
          'libelle': '1er trimestre',
          'statut': 'CLOTUREE',
          'selectionnable': true,
          'cases': [
            {
              'cibleKey': 'TRIMESTER:SOUS_PERIODE:1',
              'code': 'P1',
              'libelle': '1ère période',
              'statut': 'CLOTUREE',
              'selectionnable': true,
            },
            {
              'cibleKey': 'TRIMESTER:SOUS_PERIODE:2',
              'code': 'P2',
              'libelle': '2ème période',
              'statut': 'CLOTUREE',
              'selectionnable': true,
            },
          ],
        },
      ],
    },
  ],
  'blocs': [
    {
      'classroomId': 'k7a',
      'classe': '7e A',
      'levelId': 'l7',
      'niveau': '7ème (CTEB)',
      'cycleId': 'c1',
      'cycle': 'Éducation de base',
      'provisoire': true,
      'motifs': [
        {
          'code': 'EXAMEN_INCOMPLET',
          'cibleKey': 'TRIMESTER:PERIODE:2',
          'libelle': '2ème trimestre',
          'saisis': 5,
          'total': 8,
        },
      ],
      'effectif': 11,
      'elevesClasses': 10,
      'nonClasses': 1,
      'moyenneClasse': 55.20,
      'reussites': 5,
      'vide': false,
      'eleves': [
        _student(
          's1',
          'TSHALA',
          'KASONGO',
          'Sarah',
          'FEMALE',
          place: 1,
          pourcentage: 78.12,
          mention: 'DISTINCTION',
        ),
        _student(
          's2',
          'MBAYA',
          'NUMBI',
          'Emmanuel',
          'MALE',
          place: 2,
          exAequo: true,
          pourcentage: 64.0,
          mention: 'SATISFACTION',
        ),
        _student(
          's3',
          'BUKASA',
          'NUMBI',
          'Gloria',
          'FEMALE',
          place: 6,
          pourcentage: 46.1,
        ),
        _student(
          's4',
          'KABEYA',
          'ILUNGA',
          'Joël',
          'MALE',
          nonClasse: true,
          place: 9,
          pourcentage: 0,
          mention: 'PASSABLE',
          decision: 'DOUBLE',
        ),
      ],
    },
  ],
};

Map<String, dynamic> _cell(
  String ligneId,
  Object? total, {
  Object? max,
  Object? pourcentage,
  bool meilleure = false,
}) => {
  'ligneId': ligneId,
  'total': total,
  'max': max,
  'pourcentage': pourcentage,
  'meilleure': meilleure,
};

Map<String, dynamic> gridJson() => {
  'entete': {
    'classroomId': 'k7a',
    'classe': '7e A',
    'titulaire': null,
    'anneeScolaire': '2026-2027',
    'portee': 'PERIODE',
    'porteeId': 'p2',
    'porteeLibelle': '2ème trimestre',
    'effectif': 11,
    'classes': 10,
    'unite': 'PERIODE',
    'cibleKey': 'TRIMESTER:PERIODE:2',
    'cibleCode': 'T2',
    'cibleStatut': 'PROVISOIRE',
    'ciblesOffertes': [
      {
        'cibleKey': 'TRIMESTER:PERIODE:2',
        'code': 'T2',
        'libelle': '2ème trimestre',
        'statut': 'PROVISOIRE',
      },
    ],
    'levelId': 'l7',
    'niveau': '7ème (CTEB)',
    'provisoire': true,
    'motifs': [
      {
        'code': 'EXAMEN_INCOMPLET',
        'cibleKey': 'TRIMESTER:PERIODE:2',
        'libelle': '2ème trimestre',
        'saisis': 5,
        'total': 8,
      },
    ],
    'seuil': 50,
    'moyenneClasse': 55.20,
    'reussites': 5,
    'aujourdhui': '2027-04-15',
    'situationAt': '2027-04-15T09:12:03Z',
  },
  'parties': [
    {
      'id': 'lang',
      'libelle': 'Langues',
      'branches': [
        {
          'ligneId': 'fr',
          'libelle': 'Français',
          'libelleCourt': 'Français',
          'max': 80.00,
          'moyenneClasse': 58.20,
          'sousLaMoitie': 3,
          'moyennePoints': 46.56,
        },
      ],
    },
  ],
  'maxTotal': 440.00,
  'eleves': [
    {
      ..._student(
        's1',
        'TSHALA',
        'KASONGO',
        'Sarah',
        'FEMALE',
        place: 1,
        pourcentage: 77.95,
        mention: 'DISTINCTION',
      ),
      'totaux': [
        _cell('fr', 68.00, max: 80.00, pourcentage: 85.00, meilleure: true),
      ],
      'total': 343.00,
      'max': 440.00,
    },
    {
      ..._student(
        's2',
        'MBAYA',
        'NUMBI',
        'Emmanuel',
        'MALE',
        place: 2,
        pourcentage: 70.0,
        mention: 'DISTINCTION',
      ),
      'totaux': [_cell('fr', 34.00, max: 40.00, pourcentage: 85.00)],
      'total': 300.00,
      'max': 420.00,
    },
    {
      ..._student('s4', 'KABEYA', 'ILUNGA', 'Joël', 'MALE', nonClasse: true),
      'totaux': [_cell('fr', null, meilleure: true)],
      'total': null,
      'max': 400,
    },
  ],
};

/// Une réponse d'avant la v1 : ni cible, ni maxima par case.
Map<String, dynamic> legacyGridJson() => {
  'entete': {
    'classe': '7e A',
    'anneeScolaire': '2026-2027',
    'porteeLibelle': 'Année',
    'effectif': 1,
    'classes': 1,
  },
  'parties': [
    {
      'id': 'lang',
      'libelle': 'Langues',
      'branches': [
        {'ligneId': 'fr', 'libelle': 'Français', 'max': 20},
      ],
    },
  ],
  'maxTotal': 20,
  'eleves': [
    {
      'studentId': 's1',
      'nom': 'TSHALA',
      'prenom': 'Sarah',
      'totaux': [
        {'ligneId': 'fr', 'total': 12},
      ],
      'total': 12,
      'pourcentage': 60,
      'place': 1,
    },
  ],
};

Map<String, dynamic> _ranked(
  String id,
  String classe,
  int place, {
  String genre = 'MALE',
  Object? pourcentage = 85.0,
  String? mention,
}) => {
  'place': place,
  'exAequo': false,
  'studentId': id,
  'nom': 'MBAYA',
  'postnom': 'NUMBI',
  'prenom': 'Emmanuel',
  'genre': genre,
  'classroomId': 'k-$classe',
  'classe': classe,
  'levelId': 'l7',
  'niveau': '7ème (CTEB)',
  'total': 68.00,
  'max': 80.00,
  'pourcentage': pourcentage,
  'mention': mention,
};

Map<String, dynamic> branchesJson() => {
  'entete': _scopeHeader(),
  'grilles': [
    {
      'classes': [
        {'classroomId': 'k7a', 'classe': '7e A'},
        {'classroomId': 'k7b', 'classe': '7e B'},
      ],
      'branches': [
        {
          'ligneBaremeId': 'fr',
          'libelle': 'Français',
          'partie': 'Langues',
          'ordre': 1,
          'max': 80.00,
          'eleves': 31,
          'moyenne': 55.40,
          'sousLaMoitie': 9,
          'laureats': [_ranked('s2', '7e A', 1)],
          'classement': [
            _ranked('s2', '7e A', 1),
            _ranked('s5', '7e B', 2, pourcentage: 80.0),
          ],
        },
        {'libelle': 'sans identifiant'},
      ],
    },
  ],
};

Map<String, dynamic> leadersJson() => {
  'entete': _scopeHeader(
    extra: {
      'classementSur': {'scope': 'LEVEL', 'id': 'l7', 'libelle': '7ème (CTEB)'},
    },
  ),
  'principale': [
    _ranked(
      's9',
      '7e B',
      1,
      genre: 'FEMALE',
      pourcentage: 88.40,
      mention: 'GRANDE_DISTINCTION',
    ),
  ],
  'parCycle': [
    {
      'cycleId': 'c1',
      'libelle': 'Primaire',
      'eleves': [_ranked('s1', '6e A', 1)],
    },
  ],
  'parNiveau': [
    {
      'levelId': 'l1',
      'libelle': '1re primaire',
      'cycleId': 'c1',
      'eleves': [_ranked('s3', '1re A', 1)],
    },
  ],
};
