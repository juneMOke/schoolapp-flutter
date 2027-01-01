import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_overview.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/untreated_lesson.dart';
import 'package:school_app_flutter/features/school_programmes/domain/repositories/school_programmes_repository.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/cubit/school_programmes_cubit.dart';

import 'programmes_fixture.dart';

class _Repository extends Mock implements SchoolProgrammesRepository {}

void main() {
  late _Repository repository;
  late SchoolProgrammesCubit cubit;

  setUpAll(() {
    registerFallbackValue(UntreatedDecision.accepted);
    registerFallbackValue(opUntreated.waiting.first);
  });

  setUp(() {
    repository = _Repository();
    when(
      () => repository.overview(
        academicYearId: 'y',
        levelId: any(named: 'levelId'),
      ),
    ).thenAnswer((_) async => Right(opOverview));
    when(
      () => repository.detail(any()),
    ).thenAnswer((_) async => Right(opDetail));
    when(
      () => repository.untreated(
        academicYearId: 'y',
        levelId: any(named: 'levelId'),
      ),
    ).thenAnswer((_) async => Right(opUntreated));
    cubit = SchoolProgrammesCubit(
      repository: repository,
      academicYearId: () async => 'y',
      schoolToday: () => opToday,
    );
  });

  tearDown(() => cubit.close());

  test('la liste, puis une panne au rechargement', () async {
    await cubit.load();
    expect(cubit.state.load, ProgrammesLoad.ready);
    when(
      () => repository.overview(academicYearId: 'y', levelId: null),
    ).thenAnswer((_) async => const Left(NetworkFailure()));
    await cubit.load();
    expect(cubit.state.load, ProgrammesLoad.failure);
  });

  test('changer vite de niveau : la dernière demande gagne', () async {
    final slow = Completer<Either<Failure, ProgrammesOverview>>();
    when(
      () => repository.overview(academicYearId: 'y', levelId: 'n8'),
    ).thenAnswer((_) => slow.future);
    await cubit.load();
    cubit.showLevel('n8');
    await pumpEventQueue();
    cubit.showLevel('n7');
    await pumpEventQueue();
    slow.complete(const Right(ProgrammesOverview(levelId: 'n8')));
    await pumpEventQueue();
    expect(cubit.state.overview.levelId, 'n7');
    expect(cubit.state.load, ProgrammesLoad.ready);
  });

  test(
    'un lien direct vers les leçons non traitées attend le niveau',
    () async {
      cubit.follow(view: ProgrammesView.untreated);
      await cubit.load();
      await pumpEventQueue();
      verify(
        () => repository.untreated(academicYearId: 'y', levelId: 'n7'),
      ).called(greaterThanOrEqualTo(1));
      expect(cubit.state.untreatedLoad, ProgrammesLoad.ready);
    },
  );

  test('un lien direct vers un ordre en cours ouvre le programme', () async {
    cubit.follow(
      view: ProgrammesView.all,
      programmeId: 'maths',
      ordering: true,
    );
    await pumpEventQueue();
    expect(cubit.state.detail?.id, 'maths');
    expect(cubit.state.ordering, isTrue);
    cubit.follow(view: ProgrammesView.all);
    expect(cubit.state.programmeId, isNull);
    expect(cubit.state.ordering, isFalse);
  });

  test(
    'un geste remplace le programme, même si une lecture traînait',
    () async {
      cubit.openProgramme('maths');
      await pumpEventQueue();
      final slow = Completer<Either<Failure, ProgrammeDetail>>();
      when(() => repository.detail('maths')).thenAnswer((_) => slow.future);
      unawaited(cubit.load());
      await pumpEventQueue();
      final saved = ProgrammeDetail(summary: opDetail.summary, revision: 5);
      cubit.apply(saved, touched: {'c4'});
      slow.complete(Right(opDetail));
      await pumpEventQueue();
      expect(cubit.state.detail?.revision, 5);
      expect(cubit.state.flash?.keys, {'c4'});
    },
  );

  test('accepter un motif range la leçon ; un refus la laisse', () async {
    await cubit.load();
    cubit.showView(ProgrammesView.untreated);
    await pumpEventQueue();
    final lesson = cubit.state.untreated.waiting.first;
    when(
      () => repository.decide(any(), any(), message: any(named: 'message')),
    ).thenAnswer((_) async => const Left(NetworkFailure()));
    expect(
      await cubit.decide(lesson, UntreatedDecision.accepted),
      isA<NetworkFailure>(),
    );
    expect(cubit.state.untreated.waiting.length, 2);

    when(
      () => repository.decide(any(), any(), message: any(named: 'message')),
    ).thenAnswer(
      (_) async => Right(
        UntreatedLesson(
          lessonId: lesson.lessonId,
          courseId: lesson.courseId,
          lessonTitle: lesson.lessonTitle,
          chapterTitle: lesson.chapterTitle,
          subject: lesson.subject,
          className: lesson.className,
          decision: UntreatedDecision.accepted,
        ),
      ),
    );
    expect(await cubit.decide(lesson, UntreatedDecision.accepted), isNull);
    expect(cubit.state.untreated.waiting.length, 1);
    expect(cubit.state.untreated.seen.first.key, lesson.key);
  });
}
