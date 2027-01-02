import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart' show Right;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/components/controls/eteelo_filter_chip.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/features/class_evaluations/data/class_evaluations_wire.dart';
import 'package:school_app_flutter/features/class_evaluations/data/evaluation_writes_wire.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/repositories/class_evaluations_repository.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/cubit/class_evaluations_cubit.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/pages/class_evaluations_page.dart';

import '../../helpers/capture_bench.dart';
import '../class_courses/class_courses_fixture.dart' show ccClasses;

class EvaluationsRepository extends Mock
    implements ClassEvaluationsRepository {}

class _Auth extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

const _names = [
  'Kabeya Mwamba Jean',
  'Ilunga Ngoy Grâce',
  'Mbuyi Tshimanga Patrick',
  'Nsimba Lukoki Esther',
  'Kasongo Banza Daniel',
  'Mukendi Kalonji Ruth',
];

Map<String, dynamic> _room(int students) => {
  'id': 'k1',
  'nom': '7e CTEB A',
  'effectif': students,
};

Map<String, dynamic> _line(
  String id,
  String type,
  String? title,
  String date, {
  int marks = 6,
  double? average,
  bool published = true,
}) => {
  'id': id,
  'type': type,
  'titre': title,
  'date': date,
  'maxPoints': 20,
  'poids': 1,
  'notes': marks,
  'moyenne': average,
  'brouillon': false,
  'notesPubliees': published && marks > 0,
};

Map<String, dynamic> _course(
  String id,
  String branch, {
  double? average,
  double? delta,
  int flagged = 0,
  int graded = 5,
  String? stopped,
  List<Object> latest = const [],
}) => {
  'id': id,
  'branche': branch,
  'enseignant': {'id': 't$id', 'nom': 'Ilunga Mpiana', 'sexe': 'M'},
  'notees': graded,
  'total': 6,
  'moyenne': average,
  'ecart': delta,
  'auDessus50': 11,
  'notesEleves': graded == 0 ? 0 : 18,
  'signales': flagged,
  'arreteLe': stopped,
  'dernieres': latest,
};

Map<String, dynamic> _alert(String id, String branch, double percent) => {
  'coursId': id,
  'branche': branch,
  'pourcentage': percent,
  'motifs': ['SOUS_50', 'BAISSE', 'ABSENCES'],
  'baisse': -16.0,
  'absences': 2,
};

/// Une classe ordinaire, le 12 janvier 2027.
Map<String, dynamic> cePage({int students = 18}) => {
  'classe': {..._room(students), 'moyenne': 59.2, 'notees': 56, 'total': 68},
  'periode': {'id': 'p2', 'libelle': 'Période 2'},
  'cours': [
    _course(
      'c1',
      'Algèbre',
      average: 46.1,
      delta: -3.5,
      flagged: 4,
      latest: [
        _line('e2', 'DEVOIR', 'Devoir 1', '2027-01-08', average: 48),
        _line(
          'e1',
          'INTERRO',
          null,
          '2026-12-10',
          average: 61.5,
          published: false,
        ),
      ],
    ),
    _course('c2', 'Français', average: 64, delta: 1, flagged: 1),
    _course('c3', 'Éducation civique et morale', graded: 0),
    _course('c4', 'Latin', average: 71, stopped: '2027-01-05T08:00:00Z'),
  ],
  'eleves': [
    {
      'id': 's1',
      'nom': _names[0],
      'sexe': 'M',
      'coursNotes': 9,
      'cours': [
        _alert('c1', 'Algèbre', 31.2),
        _alert('c2', 'Français', 42),
        _alert('c5', 'Physique', 38),
        _alert('c6', 'Éducation civique et morale', 44),
      ],
    },
    {
      'id': 's2',
      'nom': _names[1],
      'sexe': 'F',
      'coursNotes': 9,
      'cours': [_alert('c1', 'Algèbre', 45)],
    },
  ],
  'aVenir': [
    {
      ..._line('e9', 'DEVOIR', 'Devoir 2', '2027-01-14', marks: 0),
      'coursId': 'c1',
      'branche': 'Algèbre',
    },
  ],
};

Map<String, dynamic> ceCoursePage() => {
  'cours': {
    'id': 'c1',
    'branche': 'Algèbre',
    'classe': _room(6),
    'enseignant': {'id': 't1', 'nom': 'Ilunga Mpiana', 'sexe': 'M'},
    'moyenne': 46.1,
    'notees': 3,
    'total': 4,
    'signales': 2,
    'arreteLe': null,
  },
  'periodes': [
    {
      'id': 'p1',
      'libelle': 'Période 1',
      'statut': 'CLOTUREE',
      'examen': false,
      'enCours': false,
      'evaluations': [
        _line('e0', 'INTERRO', 'Interrogation 1', '2026-10-12', average: 66),
      ],
    },
    {
      'id': 'p2',
      'libelle': 'Période 2',
      'statut': 'OUVERTE',
      'examen': false,
      'enCours': true,
      'evaluations': [
        _line('e1', 'INTERRO', 'Interrogation 2', '2026-12-10', average: 61.5),
        _line('e2', 'DEVOIR', 'Devoir 1', '2027-01-08', average: 48),
        _line('e9', 'DEVOIR', 'Devoir 2', '2027-01-14', marks: 0),
      ],
    },
  ],
  'eleves': [
    for (final (i, name) in _names.indexed)
      {
        'id': 's${i + 1}',
        'nom': name,
        'sexe': 'M',
        'rang': i == 5 ? null : 5 - i,
        'pourcentage': i == 5 ? null : 31.2 + i * 12,
        'motifs': i < 2 ? ['SOUS_50'] : <String>[],
        'baisse': null,
        'absences': 0,
        'parEvaluation': [
          for (final (j, e) in ['e0', 'e1', 'e2'].indexed)
            {
              'evaluationId': e,
              'pourcentage': 30.0 + i * 10 - j * 4,
              'statut': 'NOTEE',
            },
        ],
      },
  ],
};

Map<String, dynamic> ceSheetPage({bool graded = true, bool published = true}) =>
    {
      ..._line(
          graded ? 'e2' : 'e9',
          'DEVOIR',
          graded ? 'Devoir 1' : 'Devoir 2',
          graded ? '2027-01-08' : '2027-01-14',
        )
        ..remove('notes')
        ..remove('notesPubliees'),
      'version': 4,
      'coursId': 'c1',
      'branche': 'Algèbre',
      'classe': _room(6),
      'enseignant': {'id': 't1', 'nom': 'Ilunga Mpiana', 'sexe': 'M'},
      'dureeMinutes': 30,
      'periode': 'Période 2',
      'chapitres': [
        {'id': 'h1', 'titre': 'Équations'},
      ],
      'programme': ['Équations du premier degré'],
      'consignes': 'Calculatrice interdite.',
      'questions': [
        if (graded)
          {
            'id': 'q1',
            'ordre': 1,
            'enonce': 'Résoudre 2x + 3 = 7.',
            'points': 5,
            'reponseAttendue': 'x = 2',
          },
      ],
      'publication': {
        'sujet': null,
        'corrige': null,
        'notes': graded && published ? '2027-01-09T09:00:00Z' : null,
      },
      'resultats': graded
          ? {
              'notes': 5,
              'moyenne': 48.0,
              'min': 22.0,
              'max': 100.0,
              'sous50': 3,
              'de50a69': 1,
              'des70': 1,
              'tranches': [0, 0, 1, 1, 1, 1, 0, 0, 0, 1],
            }
          : null,
      'comparaison': graded ? {'id': 'e1', 'titre': 'Interrogation 2'} : null,
      'eleves': [
        for (final (i, name) in _names.indexed)
          {
            'id': 's${i + 1}',
            'nom': name,
            'sexe': 'M',
            'points': graded && i < 5 ? 4.4 + i * 3.9 : null,
            'pourcentage': graded && i < 5 ? 22 + i * 19.5 : null,
            'statut': graded ? (i < 5 ? 'NOTEE' : 'ABSENT_JUSTIFIE') : null,
            'ecart': graded && i < 5 ? i * 4.0 - 8 : null,
          },
      ],
      'precedente': graded ? 'e1' : 'e2',
      'suivante': graded ? 'e9' : null,
    };

/// Ce que l'assistant de la direction reçoit : deux classes, la période 1 est
/// clôturée et n'y est pas.
Map<String, dynamic> cePreparation() => {
  'aujourdhui': '2027-01-12',
  'cours': [
    for (final (id, room, name) in const [
      ('c1', 'k1', '7e CTEB A'),
      ('c2', 'k2', '7e CTEB B'),
    ])
      {
        'id': id,
        'branche': 'Algèbre',
        'classe': {'id': room, 'nom': name, 'effectif': 18},
        'enseignant': {'id': 't1', 'nom': 'Ilunga Mpiana', 'sexe': 'M'},
        'maxPeriode': 20,
        'maxExamen': 40,
        'maxParJour': 20,
        'jours': ['2027-01-14', '2027-01-19', '2027-01-21'],
        'periodes': [
          {
            'id': 'p2',
            'periodeScolaireId': 's1',
            'ordre': 2,
            'libelle': 'Période 2',
            'examen': false,
            'debut': '2026-11-16',
            'fin': '2027-02-06',
            'evaluations': [
              if (id == 'c1') ...[
                {'id': 'e2', 'type': 'DEVOIR', 'date': '2027-01-08'},
                {'id': 'e9', 'type': 'DEVOIR', 'date': '2027-01-14'},
              ],
            ],
          },
          {
            'id': 's1',
            'periodeScolaireId': 's1',
            'ordre': 1,
            'libelle': 'Examen 1',
            'examen': true,
            'debut': '2026-09-07',
            'fin': '2027-02-13',
            'evaluations': <Object>[],
          },
        ],
        'chapitres': [
          {'id': 'h1-$id', 'titre': 'Équations'},
          {'id': 'h2-$id', 'titre': 'Fractions'},
        ],
      },
  ],
};

/// L'évaluation à venir, avec ou sans sujet, telle que la direction la modifie.
Map<String, dynamic> ceEditable({
  bool draft = false,
  bool subject = true,
  int version = 4,
}) => {
  ...ceSheetPage(graded: false),
  'version': version,
  'modifiable': true,
  'brouillon': draft,
  'sousPeriodeId': 'p2',
  'maxPoints': 20,
  'modeRemise': 'EN_LIGNE',
  'heureLimite': '18:00',
  'depotTardifPermis': true,
  'chapitres': [
    {'id': 'h1-c1', 'titre': 'Équations'},
  ],
  'direction': {
    'par': 'Mbuyi Kalala',
    'le': '2027-01-10T08:00:00Z',
    'geste': 'CREATION',
  },
  'questions': [
    if (subject) {'id': 'q1', 'ordre': 1, 'enonce': 'Résoudre.', 'points': 20},
  ],
};

/// Un jour proposé par l'assistant ; la page derrière montre aussi des dates.
Finder ceDay(String day) => find.descendant(
  of: find.byType(EteeloFilterChip),
  matching: find.textContaining(day),
);

/// La page sur un serveur simulé, le 12 janvier 2027.
class CeBench {
  late EvaluationsRepository repository;
  late ClassEvaluationsCubit cubit;
  int _ids = 0;

  void serve({Map<String, dynamic>? classroom}) {
    repository = EvaluationsRepository();
    when(() => repository.classroom(any())).thenAnswer(
      (_) async => Right(ClassEvaluationsWire.classroom(classroom ?? cePage())),
    );
    when(() => repository.course(any())).thenAnswer(
      (_) async => Right(ClassEvaluationsWire.course(ceCoursePage())),
    );
    when(() => repository.evaluation(any())).thenAnswer(
      (call) async => Right(
        ClassEvaluationsWire.evaluation(
          ceSheetPage(graded: call.positionalArguments.single != 'e9'),
        ),
      ),
    );
    _ids = 0;
    when(
      () => repository.preparation(any(), semesters: any(named: 'semesters')),
    ).thenAnswer(
      (_) async => Right(EvaluationWritesWire.preparation(cePreparation())),
    );
    cubit = ClassEvaluationsCubit(
      repository: repository,
      classes: () async => ccClasses,
      newId: () => 'n${++_ids}',
    );
  }

  Future<void> show(
    WidgetTester tester, {
    Size size = const Size(1280, 1400),
    double scale = 1,
    bool manage = false,
  }) async {
    addTearDown(cubit.close);
    final auth = _Auth();
    when(() => auth.state).thenReturn(
      AuthState(
        status: AuthStatus.authenticated,
        permissions: [
          'academics.evaluation.review',
          if (manage) 'academics.evaluation.manage',
        ],
      ),
    );
    await CaptureBench.pump(
      tester,
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: auth),
          BlocProvider<ClassEvaluationsCubit>.value(value: cubit),
        ],
        child: ClassEvaluationsPage(now: () => DateTime(2027, 1, 12, 9)),
      ),
      size: size,
      textScale: scale,
    );
    await tester.pumpAndSettle();
  }

  Future<void> close(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox());

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder.first);
    await tester.pumpAndSettle();
    await tester.tap(finder.first);
    await tester.pumpAndSettle();
  }
}
