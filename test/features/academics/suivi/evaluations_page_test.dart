import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart' show Right;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/evaluation_sujet.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/sujet_question.dart';
import 'package:school_app_flutter/features/academics/domain/repositories/evaluation_gesture_repository.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/suivi/create_evaluations_usecase.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/suivi/update_evaluation_usecase.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/evaluation_tools.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/suivi/evaluations_cubit.dart';
import 'package:school_app_flutter/features/academics/presentation/pages/evaluations_page.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/popins/student_marks_popin.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';

import '../../../helpers/capture_bench.dart';
import 'suivi_fixture.dart';

class _Evaluations extends MockCubit<EvaluationsState>
    implements EvaluationsCubit {}

class _Auth extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

final _noCreation = CreateEvaluationsUseCase(
  create: (_, _) => throw UnimplementedError(),
  saveSujet: (_, {required cadre, required questions}) =>
      throw UnimplementedError(),
  newId: () => 'x',
);

final _noUpdate = UpdateEvaluationUseCase(
  gestures: _Gestures(),
  saveSujet: (_, {required cadre, required questions, maxPoints}) =>
      throw UnimplementedError(),
);

class _Gestures extends Mock implements EvaluationGestureRepository {}

void main() {
  setUpAll(() => CaptureBench.realFonts = true);

  late _Evaluations cubit;

  Widget page(
    EvaluationsState state, {
    List<String> permissions = const ['academics.grade.write'],
  }) {
    cubit = _Evaluations();
    when(() => cubit.state).thenReturn(state);
    when(cubit.load).thenAnswer((_) async {});
    final auth = _Auth();
    when(() => auth.state).thenReturn(
      AuthState(status: AuthStatus.authenticated, permissions: permissions),
    );
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: auth),
        BlocProvider<EvaluationsCubit>.value(value: cubit),
      ],
      child: EvaluationsPage(
        tools: EvaluationTools(
          create: _noCreation,
          update: _noUpdate,
          watchSends: (_) => () {},
          days: (_, _) async => const [],
          newId: () => 'x',
          readSujet: (_) async => const Right(
            EvaluationSujet(
              questions: [
                SujetQuestion(
                  id: 'q1',
                  enonce: 'Simplifie la fraction 12/18.',
                  points: 4,
                ),
                SujetQuestion(
                  id: 'q2',
                  enonce: 'Range ces nombres du plus petit au plus grand.',
                  points: 6,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> close(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox());

  final empty = suiviReady.copyWith(courses: const []);
  final screens = {
    'cours': suiviReady,
    'afaire': suiviReady.copyWith(list: EvaluationsList.todo),
    'avenir': suiviReady.copyWith(list: EvaluationsList.coming),
    'periode': suiviReady.copyWith(courseId: 'k7a'),
    'examen': suiviReady.copyWith(
      courseId: 'k7a',
      periodId: 'sem2',
      periodIsExam: true,
    ),
    'aucune': suiviReady.copyWith(courseId: 'k8a'),
    'arretes': suiviStopped,
    'arrete': suiviStopped.copyWith(courseId: 'k7a'),
    'vide': empty,
    'charge': EvaluationsState(today: suiviToday),
    'panne': EvaluationsState(
      today: suiviToday,
      status: EvaluationsStatus.failure,
      failure: const NetworkFailure(),
    ),
  };

  const formats = [
    ('tel', Size(360, 740), 1.0),
    ('tel13', Size(360, 740), 1.3),
    ('paysage', Size(740, 360), 1.0),
    ('t7', Size(600, 960), 1.0),
    ('t10', Size(800, 1280), 1.0),
    ('t10l', Size(1280, 800), 1.0),
    ('poste', Size(1440, 900), 1.0),
    ('poste13', Size(1440, 900), 1.3),
    ('grand', Size(1920, 1080), 1.0),
  ];

  for (final (name, size, scale) in formats) {
    testWidgets('tient en $name', (tester) async {
      for (final MapEntry(:key, :value) in screens.entries) {
        await CaptureBench.pump(
          tester,
          page(value),
          size: size,
          textScale: scale,
        );
        expect(tester.takeException(), isNull, reason: '$name $key');
        await CaptureBench.shoot(tester, 'me_${name}_$key');
        await close(tester);
      }
    });

    testWidgets('les fenêtres tiennent en $name', (tester) async {
      for (final (kind, state, tooltip) in [
        ('apercu_cours', suiviReady, 'cours'),
        ('apercu_eval', screens['afaire']!, 'eval'),
        ('releve', screens['periode']!, 'releve'),
      ]) {
        await CaptureBench.pump(
          tester,
          page(state),
          size: size,
          textScale: scale,
        );
        final target = tooltip == 'releve'
            ? find.text('Notes par élève')
            : find.byIcon(Icons.visibility_outlined);
        await tester.ensureVisible(target.first);
        await tester.pump();
        await tester.tap(target.first);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        expect(tester.takeException(), isNull, reason: '$name $kind');
        await CaptureBench.shoot(tester, 'me_${name}_$kind');
        await close(tester);
      }
    });
  }

  testWidgets('sans droit de noter, pas de création', (tester) async {
    await CaptureBench.pump(
      tester,
      page(screens['aucune']!, permissions: const []),
    );
    expect(find.byIcon(Icons.add_rounded), findsNothing);
    await close(tester);
    await CaptureBench.pump(tester, page(screens['aucune']!));
    expect(find.byIcon(Icons.add_rounded), findsWidgets);
    await close(tester);
  });

  testWidgets('un cours arrêté se lit, sans rien à faire', (tester) async {
    await CaptureBench.pump(tester, page(screens['arrete']!));
    expect(find.textContaining('La direction a arrêté ce cours'), findsOne);
    expect(find.byIcon(Icons.add_rounded), findsNothing);
    expect(find.text('À noter'), findsNothing);
    expect(find.text('Cours arrêté'), findsOne);
    await close(tester);
    await CaptureBench.pump(tester, page(screens['arretes']!));
    expect(find.text('Cours arrêté'), findsOne);
    await close(tester);
    expect(suiviStopped.todo.where((i) => i.course.stopped), isEmpty);
    expect(
      suiviStopped.courses[1].isParallelTo(suiviStopped.courses.first),
      isFalse,
    );
  });

  test('ex æquo au pourcentage affiché, sans moyenne en dernier', () {
    final rows = StudentMarksPopin.ranked(
      suiviCourses.first.currentOn(suiviToday)!.students,
    );
    expect(
      [for (final r in rows) (r.rank, r.student.lastName)],
      [
        (1, 'LUKUSA'),
        (2, 'BOPE'),
        (3, 'ELONGO'),
        (3, 'KABANGA'),
        (5, 'KALALA'),
        (null, 'MBUYI'),
      ],
    );
  });
}
