import 'package:school_app_flutter/features/classes/domain/entities/offline/offline_classroom.dart';
import 'package:school_app_flutter/features/classes/presentation/widgets/classes_list_models.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_cell.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/resultats/domain/entities/decoupage.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';

/// La classe de la maquette : 7e A, onze élèves, huit cours en quatre
/// domaines, le premier trimestre clôturé, P3 en cours.
const _closed = CoteAvancement(
  statut: ResultsStatut.cloturee,
  saisissable: false,
);
const _open = CoteAvancement(statut: ResultsStatut.enCours, saisissable: true);
const _later = CoteAvancement(statut: ResultsStatut.aVenir, saisissable: false);

CotePeriode _trimestre(int n, bool locked, List<CoteAvancement> steps) =>
    CotePeriode(
      id: 'T$n',
      ordre: n,
      libelle: 'Trimestre $n',
      courant: n == 2,
      locked: locked,
      avancementExamen: steps[2],
      sousPeriodes: [
        for (var i = 0; i < 2; i++)
          CoteSousPeriode(
            id: 'P${(n - 1) * 2 + i + 1}',
            ordre: i + 1,
            locked: locked,
            avancement: steps[i],
          ),
      ],
    );

CoteCours _cours(String id, String branche, int max) => CoteCours(
  coursId: id,
  branche: branche,
  maxJournalier: max,
  maxExamen: max * 2,
);

final _domains = {
  'Langues': [_cours('fr', 'Français', 20), _cours('en', 'Anglais', 10)],
  'Mathématiques, Sciences & Technologies': [
    _cours('math', 'Mathématiques', 20),
    _cours('sc', 'Sciences', 20),
  ],
  'Univers social & environnement': [
    _cours('hist', 'Histoire', 10),
    _cours('geo', 'Géographie', 10),
    _cours('civ', 'Éducation civique', 10),
  ],
  'Développement personnel': [_cours('eps', 'Éducation physique', 10)],
};

const _names = [
  ('Mbaya', 'Numbi', 'Emmanuel'),
  ('Tshala', 'Mukeba', 'Christian'),
  ('Tshimanga', 'Mwamba', 'Dorcas'),
  ('Bukasa', 'Numbi', 'Déborah'),
  ('Mukendi', 'Kabeya', 'Rebecca'),
  ('Kalonji', 'Numbi', 'Moïse'),
  ('Ilunga', 'Mukeba', 'Patrick'),
  ('Tshala', 'Kasongo', 'Sarah'),
  ('Tshimanga', 'Ilunga', 'Bénédicte'),
  ('Bukasa', 'Numbi', 'Gloria'),
  ('Mujinga', 'Ilunga', 'Emmanuel'),
];

final coteDemoClasse = CoteClasse(
  classroomId: 'c1',
  decoupage: Decoupage.trimestre,
  periodes: [
    _trimestre(1, true, [_closed, _closed, _closed]),
    _trimestre(2, false, [_open, _open, _open]),
    _trimestre(3, false, [_later, _later, _later]),
  ],
  rubriques: [
    for (final e in _domains.entries)
      CoteRubrique(id: e.key, label: e.key, cours: e.value),
  ],
  eleves: [
    for (final (i, n) in _names.indexed)
      CoteEleve(
        studentId: 'e$i',
        lastName: n.$1,
        middleName: n.$2,
        firstName: n.$3,
      ),
  ],
);

/// L'élève sans aucune note : TSHIMANGA ILUNGA Bénédicte.
const coteDemoAbsentee = 8;

const _p2 = [12, 12, 11, 13, 13, 8, 11, 17, 0, 9, 10];
const _p3 = [14, 14, 9, 15, 11, 7, 11, 18, 0, 10, 10];

CoteCell coteDemoCell(int student, String cours, String step, double value) =>
    CoteCell(
      key: CoteCellKey(
        studentId: 'e$student',
        coursId: cours,
        colonneId: step,
        nature: step.startsWith('T')
            ? CoteNature.examen
            : CoteNature.sousPeriode,
      ),
      serverCote: value,
    );

final coteDemoCells = [
  for (final cours in _domains.values.expand((c) => c))
    for (var s = 0; s < _names.length; s++)
      if (s != coteDemoAbsentee) ...[
        for (final step in ['P1', 'P2'])
          coteDemoCell(
            s,
            cours.coursId,
            step,
            _p2[s] * cours.maxJournalier / 20,
          ),
        coteDemoCell(s, cours.coursId, 'T1', _p2[s] * cours.maxJournalier / 10),
        coteDemoCell(s, cours.coursId, 'P3', _p3[s] * cours.maxJournalier / 20),
        if (s < 6)
          coteDemoCell(
            s,
            cours.coursId,
            'P4',
            _p3[s] * cours.maxJournalier / 20,
          ),
      ],
];

final coteDemoCycles = [
  ClassesListCycleOption(
    id: 'sec',
    label: 'Cycle secondaire',
    displayOrder: 1,
    levels: [
      ClassesListLevelOption(
        schoolLevelGroupId: 'sec',
        schoolLevelGroupName: 'Cycle secondaire',
        schoolLevelId: 'n7',
        label: '7ème (CTEB)',
        displayOrder: 1,
        splitIntoClassrooms: true,
        classrooms: [
          for (final (i, name) in ['7e A', '7e B', '7e C'].indexed)
            OfflineClassroom(id: 'c${i + 1}', academicYearId: 'y', name: name),
        ],
      ),
    ],
  ),
];
