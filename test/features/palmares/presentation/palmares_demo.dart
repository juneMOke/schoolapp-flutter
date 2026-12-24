// Les données de démonstration de la spec Palmarès v2 (22/12/2026) : la 7e A
// au 2ème trimestre, provisoire (examen saisi dans 5 cours sur 8), dans la
// forme des contrats back.

String uid(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

final roomA = uid(1), roomB = uid(2), roomC = uid(3);
final level7 = uid(11), cycle2 = uid(21);
final sarah = uid(101);

const cible = 'TRIMESTER:PERIODE:2';

const _branches = [
  ('fr', 'Français', 80, 'Langues'),
  ('en', 'Anglais', 40, 'Langues'),
  ('ma', 'Mathématiques', 80, 'Mathématiques, sciences & technologie'),
  ('sc', 'Sciences', 80, 'Mathématiques, sciences & technologie'),
  ('hi', 'Histoire', 40, 'Univers social & environnement'),
  ('ge', 'Géographie', 20, 'Univers social & environnement'),
  ('ci', 'Éducation civique', 20, 'Univers social & environnement'),
  ('ph', 'Éducation physique', 20, 'Développement personnel'),
];

const _pupils = [
  ('TSHALA', 'KASONGO', 'Sarah', 'FEMALE', [58, 30, 70, 67, 32, 16, 15, 15]),
  ('MBAYA', 'NUMBI', 'Emmanuel', 'MALE', [61, 31, 55, 57, 39, 13, 12, 12]),
  ('BUKASA', 'NUMBI', 'Déborah', 'FEMALE', [62, 26, 54, 50, 32, 14, 17, 12]),
  ('TSHIMANGA', 'MWAMBA', 'Dorcas', 'FEMALE', [54, 29, 41, 37, 28, 12, 15, 9]),
  ('ILUNGA', 'MUKEBA', 'Patrick', 'MALE', [41, 22, 46, 43, 21, 10, 14, 13]),
  ('BUKASA', 'NUMBI', 'Gloria', 'FEMALE', [41, 25, 38, 34, 22, 11, 12, 9]),
  ('MUKENDI', 'KABEYA', 'Rebecca', 'FEMALE', [40, 22, 42, 33, 20, 10, 11, 10]),
  ('MUJINGA', 'ILUNGA', 'Emmanuel', 'MALE', [35, 26, 35, 47, 14, 7, 8, 9]),
  ('TSHALA', 'MUKEBA', 'Christian', 'MALE', [31, 28, 53, 19, 12, 8, 11, 7]),
  ('KALONJI', 'NUMBI', 'Moïse', 'MALE', [19, 16, 28, 46, 12, 12, 12, 10]),
];

String? _mention(double p) => p >= 90
    ? 'PLUS_GRANDE_DISTINCTION'
    : p >= 80
    ? 'GRANDE_DISTINCTION'
    : p >= 70
    ? 'DISTINCTION'
    : p >= 60
    ? 'SATISFACTION'
    : p >= 50
    ? 'PASSABLE'
    : null;

double _percent(int total) => (100 * total / 380 * 100).round() / 100;

Map<String, dynamic> _line(int i) {
  final (nom, postnom, prenom, genre, marks) = _pupils[i];
  // 303/380 = 79,74 : la maquette arrondit la 1re à 80 et la dit « Grande
  // distinction ».
  final p = i == 0 ? 80.0 : _percent(marks.fold(0, (a, b) => a + b));
  return {
    'studentId': uid(101 + i),
    'nom': nom,
    'postnom': postnom,
    'prenom': prenom,
    'genre': genre,
    'nonClasse': false,
    'place': i + 1,
    'exAequo': false,
    'pourcentage': p,
    'mention': _mention(p),
  };
}

final _unranked = {
  'studentId': uid(111),
  'nom': 'TSHIMANGA',
  'postnom': 'ILUNGA',
  'prenom': 'Bénédicte',
  'genre': 'FEMALE',
  'nonClasse': true,
};

final _motifs = [
  {
    'code': 'EXAMEN_INCOMPLET',
    'cibleKey': cible,
    'libelle': '2ème trimestre',
    'saisis': 5,
    'total': 8,
  },
];

Map<String, dynamic> _header(
  String scope,
  String? id,
  String label,
  bool prov,
) => {
  'anneeScolaire': '2026-2027',
  'academicYearId': 'y1',
  'scope': scope,
  'scopeId': id,
  'scopeLibelle': label,
  'cibleKey': cible,
  'cibleCode': 'T2',
  'cibleLibelle': '2ème trimestre',
  'cibleStatut': prov ? 'PROVISOIRE' : 'CLOTUREE',
  'ciblesOffertes': const [],
  'provisoire': prov,
  'motifs': prov
      ? [
          {
            'code': 'EXAMEN_INCOMPLET',
            'cibleKey': cible,
            'libelle': '2ème trimestre',
            'saisis': 5,
            'total': 8,
            'classes': [
              {'classroomId': roomA, 'classe': '7e A', 'saisis': 5, 'total': 8},
            ],
          },
        ]
      : const [],
  'vide': false,
  'seuil': 50,
  'classes': 1,
  'effectif': 11,
  'elevesClasses': 10,
  'nonClasses': 1,
  'aujourdhui': '2027-04-15',
  'situationAt': '2027-04-15T09:12:03Z',
};

Map<String, dynamic> _case(int n, String statut, int? moyenne) => {
  'cibleKey': 'TRIMESTER:SOUS_PERIODE:$n',
  'code': 'P$n',
  'libelle': n == 1
      ? '1ère période'
      : '$n'
            'ème période',
  'statut': statut,
  'moyenne': moyenne,
  'selectionnable': moyenne != null,
};

Map<String, dynamic> _group(int n, String l, String s, int m, List<Object> c) =>
    {
      'cibleKey': 'TRIMESTER:PERIODE:$n',
      'libelle': l,
      'statut': s,
      'moyenne': m,
      'selectionnable': true,
      'cases': c,
    };

/// La 7e A ; [provisional] : la 7e B de la maquette, elle, est définitive.
Map<String, dynamic> demoProclamation({
  bool provisional = true,
  bool empty = false,
  bool tied = false,
}) {
  final lines = [for (var i = 0; i < _pupils.length; i++) _line(i)];
  if (tied) {
    lines[2] = {...lines[2], 'place': 2, 'exAequo': true};
    lines[1] = {...lines[1], 'exAequo': true};
  }
  final header = _header('CLASSROOM', roomA, '7e A', provisional);
  return {
    'entete': empty ? {...header, 'elevesClasses': 0, 'vide': true} : header,
    'frises': [
      {
        'rythme': 'TRIMESTER',
        'uniteCloture': 'PERIODE',
        'cycles': [
          {'id': cycle2, 'libelle': 'Cycle secondaire'},
        ],
        'groupes': [
          _group(1, '1er trimestre', 'CLOTUREE', 55, [
            _case(1, 'CLOTUREE', 53),
            _case(2, 'CLOTUREE', 56),
          ]),
          _group(2, '2ème trimestre', 'PROVISOIRE', 57, [
            _case(3, 'CLOTUREE', 58),
            _case(4, 'CLOTUREE', 58),
          ]),
          _group(3, '3ème trimestre', 'EN_COURS', 61, [
            _case(5, 'EN_COURS', 61),
            _case(6, 'A_VENIR', null),
          ]),
        ],
        'annee': {
          'cibleKey': 'TRIMESTER:ANNEE',
          'statut': 'EN_COURS',
          'moyenne': 56,
          'selectionnable': true,
        },
      },
    ],
    'classesNiveau': [
      {'classroomId': roomA, 'classe': '7e A', 'provisoire': provisional},
      {'classroomId': roomB, 'classe': '7e B', 'provisoire': false},
      {'classroomId': roomC, 'classe': '7e C', 'provisoire': true},
    ],
    'blocs': [
      {
        'classroomId': roomA,
        'classe': '7e A',
        'levelId': level7,
        'niveau': '7ème (CTEB)',
        'cycleId': cycle2,
        'cycle': 'Cycle secondaire',
        'provisoire': provisional,
        'motifs': provisional ? _motifs : const [],
        'effectif': 11,
        'elevesClasses': empty ? 0 : 10,
        'nonClasses': empty ? 11 : 1,
        'moyenneClasse': 57.1,
        'reussites': empty ? 0 : 6,
        'vide': empty,
        'eleves': [if (!empty) ...lines, _unranked],
      },
    ],
  };
}

Map<String, dynamic> demoGrid({String? classroomId}) {
  final parts = <String>[];
  for (final b in _branches) {
    if (!parts.contains(b.$4)) parts.add(b.$4);
  }
  int best(int j) =>
      _pupils.map((p) => p.$5[j]).reduce((a, b) => a > b ? a : b);
  double pct(int mark, int max) => (10000 * mark / max).round() / 100;
  return {
    'entete': {
      'classroomId': classroomId ?? roomA,
      'classe': classroomId == roomB ? '7e B' : '7e A',
      'anneeScolaire': '2026-2027',
      'porteeLibelle': '2ème trimestre',
      'effectif': 11,
      'classes': 10,
      'cibleKey': cible,
      'cibleCode': 'T2',
      'cibleStatut': 'PROVISOIRE',
      'levelId': level7,
      'niveau': '7ème (CTEB)',
      'provisoire': true,
      'motifs': _motifs,
      'seuil': 50,
      'moyenneClasse': 57.1,
      'reussites': 6,
    },
    'parties': [
      for (final part in parts)
        {
          'id': part,
          'libelle': part,
          'branches': [
            for (final (j, b) in _branches.indexed)
              if (b.$4 == part)
                {
                  'ligneId': b.$1,
                  'libelle': b.$2,
                  'libelleCourt': b.$2,
                  'max': b.$3,
                  'moyennePoints': _pupils.fold(0, (a, p) => a + p.$5[j]) / 10,
                  'moyenneClasse':
                      _pupils.fold(0, (a, p) => a + p.$5[j]) * 10 / b.$3,
                  'sousLaMoitie': _pupils
                      .where((p) => p.$5[j] * 2 < b.$3)
                      .length,
                },
          ],
        },
    ],
    'maxTotal': 380,
    'eleves': [
      for (var i = 0; i < _pupils.length; i++)
        {
          ..._line(i),
          'total': _pupils[i].$5.fold<int>(0, (a, b) => a + b),
          'max': 380,
          'totaux': [
            for (final (j, b) in _branches.indexed)
              {
                'ligneId': b.$1,
                'total': _pupils[i].$5[j],
                'max': b.$3,
                'pourcentage': pct(_pupils[i].$5[j], b.$3),
                'meilleure': _pupils[i].$5[j] == best(j),
              },
          ],
        },
      {..._unranked, 'totaux': const []},
    ],
  };
}

Map<String, dynamic> _winner(
  int id,
  String nom,
  String postnom,
  String prenom,
  String classe,
  int place,
  num p,
) => {
  'studentId': uid(id),
  'nom': nom,
  'postnom': postnom,
  'prenom': prenom,
  'classroomId': classe == '7e A' ? roomA : roomB,
  'classe': classe,
  'levelId': level7,
  'niveau': '7ème (CTEB)',
  'place': place,
  'exAequo': false,
  'pourcentage': p,
};

Map<String, dynamic> demoLeaders() => {
  'entete': _header('LEVEL', level7, '7ème (CTEB)', true),
  'principale': [
    _winner(201, 'MWEPU', 'KABEYA', 'Josué', '7e B', 1, 85),
    _winner(101, 'TSHALA', 'KASONGO', 'Sarah', '7e A', 2, 80),
    _winner(203, 'TSHIMANGA', 'LUKUSA', 'Abigaël', '7e B', 3, 77),
    _winner(204, 'NDAYA', 'LUKUSA', 'Dorcas', '7e C', 4, 75),
    _winner(102, 'MBAYA', 'NUMBI', 'Emmanuel', '7e A', 5, 74),
    _winner(206, 'KAZADI', 'MBUYI', 'Emmanuel', '7e B', 6, 73),
    _winner(103, 'BUKASA', 'NUMBI', 'Déborah', '7e A', 7, 70),
    _winner(208, 'ILUNGA', 'MBUYI', 'Cédric', '7e B', 8, 68),
    _winner(209, 'KAZADI', 'MWAMBA', 'Isaac', '7e C', 9, 67),
    _winner(210, 'MWEPU', 'MWAMBA', 'Lydie', '7e C', 10, 64),
  ],
};

Map<String, dynamic> demoBranches() => {
  'entete': _header('LEVEL', level7, '7ème (CTEB)', true),
  'grilles': [
    {
      'classes': [
        {'classroomId': roomA, 'classe': '7e A'},
        {'classroomId': roomB, 'classe': '7e B'},
      ],
      'branches': [
        for (final (i, b) in const [
          ('Mathématiques', 201, 'MWEPU', 'KABEYA', 'Josué', '7e B', 96),
          ('Français', 206, 'KAZADI', 'MBUYI', 'Emmanuel', '7e B', 89),
          ('Sciences', 203, 'TSHIMANGA', 'LUKUSA', 'Abigaël', '7e B', 93),
          ('Anglais', 201, 'MWEPU', 'KABEYA', 'Josué', '7e B', 85),
          ('Histoire', 102, 'MBAYA', 'NUMBI', 'Emmanuel', '7e A', 98),
          ('Géographie', 101, 'TSHALA', 'KASONGO', 'Sarah', '7e A', 80),
          ('Éducation civique', 103, 'BUKASA', 'NUMBI', 'Déborah', '7e A', 85),
          ('Éducation physique', 201, 'MWEPU', 'KABEYA', 'Josué', '7e B', 90),
        ].indexed)
          {
            'ligneBaremeId': 'b$i',
            'libelle': b.$1,
            'ordre': i,
            'laureats': [_winner(b.$2, b.$3, b.$4, b.$5, b.$6, 1, b.$7)],
            'classement': const [],
          },
      ],
    },
  ],
};
