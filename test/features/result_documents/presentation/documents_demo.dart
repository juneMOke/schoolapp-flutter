// Les données de démonstration de la spec Documents v2 (22/12/2026) : dix-huit
// classes, deux cycles, dans la forme du contrat back.

String uid(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

final roomA = uid(1), roomB = uid(2), level7 = uid(11);
final cyclePrimary = uid(20), cycleSecondary = uid(21);
final emmanuel = uid(102);
const t2 = 'TRIMESTER:PERIODE:2';
const p4 = 'TRIMESTER:SOUS_PERIODE:4';

Map<String, dynamic> _case(int n, String statut, int? moyenne) => {
  'cibleKey': 'TRIMESTER:SOUS_PERIODE:$n',
  'code': 'P$n',
  'libelle': n == 1 ? '1ère période' : '$nème période',
  'statut': statut,
  'moyenne': moyenne,
  'selectionnable': moyenne != null,
};

Map<String, dynamic> _group(
  int n,
  String label,
  String statut,
  int? mean,
  List<Object> cases,
) => {
  'cibleKey': 'TRIMESTER:PERIODE:$n',
  'libelle': label,
  'statut': statut,
  'moyenne': mean,
  'selectionnable': mean != null,
  'cases': cases,
};

/// La proclamation à l'échelle de l'école : seule sa frise sert ici.
/// [december] : P3 en cours, aucun trimestre après le premier.
Map<String, dynamic> demoFrise({bool december = false, bool nothing = false}) =>
    {
      'entete': {
        'anneeScolaire': '2026-2027',
        'academicYearId': 'y1',
        'scope': 'SCHOOL',
        'scopeId': null,
        'scopeLibelle': 'Toute l’école',
        'cibleKey': t2,
        'cibleCode': 'T2',
        'cibleLibelle': '2ème trimestre',
        'cibleStatut': 'PROVISOIRE',
        'ciblesOffertes': const [],
        'provisoire': true,
        'motifs': const [],
        'vide': nothing,
        'seuil': 50,
        'classes': 18,
        'effectif': 160,
        'elevesClasses': 150,
        'nonClasses': 10,
        'aujourdhui': '2027-04-15',
        'situationAt': '2027-04-15T09:12:03Z',
      },
      'frises': [
        {
          'rythme': 'TRIMESTER',
          'uniteCloture': 'PERIODE',
          'cycles': [
            {'id': cyclePrimary, 'libelle': 'Cycle primaire'},
            {'id': cycleSecondary, 'libelle': 'Cycle secondaire'},
          ],
          'groupes': nothing
              ? [
                  _group(1, '1er trimestre', 'A_VENIR', null, [
                    _case(1, 'A_VENIR', null),
                    _case(2, 'A_VENIR', null),
                  ]),
                ]
              : [
                  _group(1, '1er trimestre', 'CLOTUREE', 59, [
                    _case(1, 'CLOTUREE', 56),
                    _case(2, 'CLOTUREE', 61),
                  ]),
                  if (december)
                    _group(2, '2ème trimestre', 'EN_COURS', 64, [
                      _case(3, 'EN_COURS', 64),
                      _case(4, 'A_VENIR', null),
                    ])
                  else
                    _group(2, '2ème trimestre', 'CLOTUREE', 63, [
                      _case(3, 'CLOTUREE', 64),
                      _case(4, 'CLOTUREE', 62),
                    ]),
                  if (december)
                    _group(3, '3ème trimestre', 'A_VENIR', null, [
                      _case(5, 'A_VENIR', null),
                      _case(6, 'A_VENIR', null),
                    ])
                  else
                    _group(3, '3ème trimestre', 'EN_COURS', 66, [
                      _case(5, 'EN_COURS', 66),
                      _case(6, 'A_VENIR', null),
                    ]),
                ],
          'annee': nothing
              ? null
              : {
                  'cibleKey': 'TRIMESTER:ANNEE',
                  'statut': 'EN_COURS',
                  'moyenne': 62,
                  'selectionnable': true,
                },
        },
      ],
      'classesNiveau': const [],
      'blocs': const [],
    };

/// [provisional] classes sur [classes] attendent encore leur scellement.
Map<String, dynamic> demoPreview({
  int classes = 18,
  int students = 160,
  int pages = 160,
  int provisional = 12,
  int ignored = 0,
  String? existing,
}) => {
  'document': 'BULLETINS',
  'scope': 'SCHOOL',
  'scopeLibelle': 'Toute l’école',
  'cibleKey': t2,
  'cibleLibelle': '2ème trimestre',
  'classes': classes,
  'eleves': students,
  'pagesEstimees': pages,
  'definitif': provisional == 0,
  'classesProvisoires': provisional,
  'classesIgnorees': ignored,
  'detail': [
    for (var i = 0; i < classes; i++)
      {
        'classroomId': uid(1 + i),
        'classe': '${1 + i ~/ 3}e ${'ABC'[i % 3]}',
        'eleves': 9,
        'provisoire': i < provisional,
        'motifs': i < provisional
            ? [
                {
                  'code': 'EXAMEN_INCOMPLET',
                  'cibleKey': t2,
                  'libelle': '2ème trimestre',
                  'saisis': 1 + i % 7,
                  'total': 8,
                },
              ]
            : const [],
      },
  ],
  'dejaGenere': existing == null
      ? null
      : {'id': existing, 'genereLe': '2027-04-02T08:00:00Z'},
};

Map<String, dynamic> demoDocument(
  int n, {
  String kind = 'BULLETINS',
  String scope = 'SCHOOL',
  String? scopeId,
  String scopeLabel = 'Toute l’école',
  String? cible = t2,
  String? cibleLabel = '2ème trimestre',
  String status = 'TERMINEE',
  String? value = 'PROVISOIRE',
  int done = 18,
  int classes = 18,
  int pages = 160,
  String at = '2026-12-20T09:00:00Z',
  String by = 'Direction',
  bool mine = false,
  bool available = true,
  String origin = 'GENERATION',
  String? partial,
  int files = 0,
  String? code,
}) => {
  'id': uid(900 + n),
  'academicYearId': 'y1',
  'document': kind,
  'scope': scope,
  'scopeId': scopeId,
  'scopeLibelle': scopeLabel,
  'studentId': null,
  'cibleKey': cible,
  'cibleLibelle': cibleLabel,
  'ordre': 'RANG',
  'fichier': files > 1 ? 'UN_PAR_CLASSE' : 'UN_SEUL',
  'statut': status,
  'valeur': value,
  'classesFaites': done,
  'classesTotal': classes,
  'classes': classes,
  'eleves': 160,
  'pages': pages,
  'genereLe': at,
  'generePar': by,
  'parMoi': mine,
  'code': code,
  'message': null,
  'fichiers': [
    for (var i = 1; i <= files; i++)
      {'rang': i, 'nom': 'Bulletins-${i}e.pdf', 'pages': 9, 'taille': 1200},
  ],
  'fichiersDisponibles': available,
  'origine': origin,
  'format': 'PDF',
  'precision': partial,
  'remplace': false,
};

/// L'historique de la planche : six documents, deux à régénérer.
List<Map<String, dynamic>> demoLines() => [
  demoDocument(
    1,
    scope: 'CLASSROOM',
    scopeId: roomA,
    scopeLabel: 'Classe 7e A',
    classes: 1,
    pages: 10,
    at: '2027-04-15T09:00:00Z',
    mine: true,
  ),
  demoDocument(
    2,
    cible: 'TRIMESTER:PERIODE:1',
    cibleLabel: '1er trimestre',
    value: 'DEFINITIF',
  ),
  demoDocument(
    3,
    kind: 'PALMARES',
    cible: 'TRIMESTER:PERIODE:1',
    cibleLabel: '1er trimestre',
    value: 'DEFINITIF',
    pages: 18,
  ),
  demoDocument(
    4,
    kind: 'GRILLE_NOTES',
    scope: 'CLASSROOM',
    scopeId: roomA,
    scopeLabel: 'Classe 7e A',
    cible: 'TRIMESTER:SOUS_PERIODE:2',
    cibleLabel: '2ème période',
    value: 'A_REGENERER',
    classes: 1,
    pages: 1,
    available: false,
    at: '2026-12-10T09:00:00Z',
    by: 'Secrétariat',
  ),
  demoDocument(
    5,
    kind: 'EVOLUTION',
    scope: 'LEVEL',
    scopeId: level7,
    scopeLabel: '7ème (CTEB)',
    cible: null,
    cibleLabel: null,
    value: 'A_REGENERER',
    classes: 3,
    pages: 31,
    available: false,
    at: '2026-12-05T09:00:00Z',
    by: 'Secrétariat',
  ),
  demoDocument(
    6,
    kind: 'PRIX',
    cible: 'TRIMESTER:PERIODE:1',
    cibleLabel: '1er trimestre',
    value: 'DEFINITIF',
    origin: 'ECRAN',
    partial: 'Prix par branche',
    available: false,
    pages: 2,
    at: '2026-11-30T09:00:00Z',
  ),
];

Map<String, dynamic> demoHistory({
  List<Map<String, dynamic>>? items,
  int? generated,
  int outdated = 2,
  String last = '2027-04-15T09:00:00Z',
  String? running,
  int? total,
}) {
  final lines = items ?? demoLines();
  return {
    'chiffres': {
      'generes': generated ?? lines.length,
      'dernierLe': lines.isEmpty ? null : last,
      'aRegenerer': outdated,
    },
    'enCours': running == null ? null : {'id': running},
    'total': total ?? lines.length,
    'items': lines,
  };
}
