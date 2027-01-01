import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart' show Right;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/features/class_courses/data/class_courses_wire.dart';
import 'package:school_app_flutter/features/class_courses/domain/entities/class_courses.dart';
import 'package:school_app_flutter/features/class_courses/domain/repositories/class_courses_repository.dart';
import 'package:school_app_flutter/features/class_courses/presentation/cubit/class_courses_cubit.dart';
import 'package:school_app_flutter/features/class_courses/presentation/pages/class_courses_page.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';

import '../../helpers/capture_bench.dart';

class CoursesRepository extends Mock implements ClassCoursesRepository {}

class _Auth extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

Map<String, Object?> ccCourse(
  String id,
  String branch, {
  String? subject,
  Map<String, Object?>? teacher,
  int? hours,
  List<Map<String, String>> sessions = const [],
  int exam = 40,
  int version = 3,
  String? stoppedAt,
}) => {
  'id': id,
  'version': version,
  'branche': branch,
  'matiere': subject,
  'enseignant': teacher,
  'heures': hours,
  'seances': sessions,
  'bareme': {'periode': 20, 'examen': exam},
  'programme': {'chapitres': 4, 'pourcentage': 58},
  'evaluations': 5,
  'arreteLe': stoppedAt,
};

Map<String, String> ccSession(String day, String start) => {
  'jour': day,
  'debut': start,
};

const ccIlunga = {
  'id': 't1',
  'nom': 'Ilunga Mpiana',
  'sexe': 'M',
  'heures': 10,
};

/// La réponse du serveur, dans les formes du contrat (§10).
Map<String, Object?> ccBody() => {
  'classe': {
    'id': 'k1',
    'nom': '7e CTEB A',
    'effectif': 18,
    'salle': '12',
    'sansGrille': false,
    'emploiDuTempsPublie': true,
  },
  'domaines': [
    {
      'id': 'd1',
      'label': 'Langues',
      'cours': [
        ccCourse(
          'c1',
          'Français',
          teacher: ccIlunga,
          hours: 2,
          sessions: [ccSession('MON', '09:10'), ccSession('TUE', '09:10:00')],
        ),
        ccCourse(
          'c2',
          'Anglais',
          hours: 3,
          sessions: [ccSession('FRI', '07:30')],
        ),
      ],
    },
    {
      'id': 'd2',
      'label': 'Domaine des sciences',
      'cours': [
        ccCourse(
          'c3',
          'Algèbre',
          subject: 'Mathématiques',
          teacher: {
            'id': 't2',
            'nom': 'Kashala Ngalula',
            'sexe': 'F',
            'heures': 6,
          },
          exam: 0,
        ),
      ],
    },
  ],
};

final ccTeachers = ClassCoursesWire.teachers({
  'enseignants': [
    {
      ...ccIlunga,
      'matieres': ['Français'],
      'memeBranche': true,
    },
    {
      'id': 't3',
      'nom': 'Nsimba Kiese',
      'sexe': 'F',
      'heures': 15,
      'matieres': ['Français'],
      'memeBranche': true,
      'conflits': [ccSession('MON', '09:10')],
    },
    {'id': 't4', 'nom': 'Nzinga Lemba', 'sexe': 'M', 'heures': 0},
    {
      'id': 't5',
      'nom': 'Banza Mujinga',
      'sexe': 'F',
      'heures': 20,
      'matieres': ['Chimie', 'Physique', 'Biologie'],
    },
  ],
});

TimetableClassOption ccClass(String id, String name, String level) =>
    TimetableClassOption(
      classroomId: id,
      name: name,
      cycleCode: 'CTEB',
      cycleName: 'CTEB',
      levelCode: level,
      levelName: level,
    );

final ccClasses = [
  ccClass('k1', '7e CTEB A', '7e CTEB'),
  ccClass('k2', '7e CTEB B', '7e CTEB'),
  ccClass('k3', '8e CTEB A', '8e CTEB'),
];

const ccFormats = [
  ('tel', Size(360, 740), 1.0),
  ('tel13', Size(360, 740), 1.3),
  ('paysage', Size(740, 360), 1.0),
  ('t7', Size(600, 960), 1.0),
  ('t7l', Size(960, 600), 1.0),
  ('t10', Size(800, 1280), 1.0),
  ('t10l', Size(1280, 800), 1.0),
  ('poste', Size(1440, 900), 1.0),
  ('poste13', Size(1440, 900), 1.3),
  ('grand', Size(1920, 1080), 1.0),
];

/// La page sur un serveur simulé.
class CcBench {
  late CoursesRepository repository;
  late ClassCoursesCubit cubit;

  static void setUp() {
    CaptureBench.realFonts = true;
    registerFallbackValue(const ClassCourse(id: '', version: 0, branch: ''));
  }

  void serve({Object? body, List<TimetableClassOption>? classes}) {
    repository = CoursesRepository();
    when(() => repository.courses(any())).thenAnswer(
      (_) async => Right(ClassCoursesWire.courses(body ?? ccBody())),
    );
    when(
      () => repository.teachers(any()),
    ).thenAnswer((_) async => Right(ccTeachers));
    cubit = ClassCoursesCubit(
      repository: repository,
      classes: () async => classes ?? ccClasses,
    );
  }

  Future<void> show(
    WidgetTester tester, {
    Size size = const Size(1280, 1400),
    double scale = 1,
  }) async {
    addTearDown(cubit.close);
    final auth = _Auth();
    when(() => auth.state).thenReturn(
      const AuthState(
        status: AuthStatus.authenticated,
        permissions: ['academics.course.write'],
      ),
    );
    await CaptureBench.pump(
      tester,
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: auth),
          BlocProvider<ClassCoursesCubit>.value(value: cubit),
        ],
        child: const ClassCoursesPage(),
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
