import 'package:school_app_flutter/features/class_journal/domain/entities/journal_day_sources.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year.dart';
import 'package:school_app_flutter/features/academics/domain/entities/classroom_summary.dart';
import 'package:school_app_flutter/features/academics/domain/entities/course_ref.dart';
import 'package:school_app_flutter/features/academics/domain/entities/course_summary.dart';
import 'package:school_app_flutter/features/academics/domain/repositories/course_repository.dart';
import 'package:school_app_flutter/features/class_journal/domain/repositories/journal_repository.dart';
import 'package:school_app_flutter/features/class_journal/domain/usecases/load_journal_sources_use_case.dart';
import 'package:school_app_flutter/features/course_programme/domain/entities/chapitre.dart';
import 'package:school_app_flutter/features/course_programme/domain/entities/programme.dart';
import 'package:school_app_flutter/features/course_programme/domain/repositories/programme_repository.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:school_app_flutter/features/schedule/domain/repositories/schedule_repository.dart';

import '../../journal_fixtures.dart';

class _MockSchedule extends Mock implements ScheduleRepository {}

class _MockCourses extends Mock implements CourseRepository {}

class _MockJournal extends Mock implements JournalRepository {}

class _MockProgramme extends Mock implements ProgrammeRepository {}

void main() {
  late _MockSchedule schedule;
  late _MockCourses courses;
  late _MockJournal journal;
  late _MockProgramme programme;
  late LoadJournalSourcesUseCase load;

  final wednesday = DateTime(2026, 10, 14);
  final year = AcademicYear(
    id: 'ay',
    name: '2026-2027',
    startDate: DateTime(2026, 10, 5),
    current: true,
  );

  setUpAll(() => registerFallbackValue(<String>{}));

  setUp(() {
    schedule = _MockSchedule();
    courses = _MockCourses();
    journal = _MockJournal();
    programme = _MockProgramme();
    load = LoadJournalSourcesUseCase(
      schedule: schedule,
      courses: courses,
      journal: journal,
      programme: programme,
      classOrder: () async => const ['room-6b'],
      evaluationRequiredFrom: () async => DateTime(2027, 2),
    );
    when(() => schedule.getMyTimetable('ay')).thenAnswer(
      (_) async => Right(timetableOf({(Weekday.wed, 's1'): 'maths-7a'})),
    );
    when(() => courses.getMyCourses()).thenAnswer(
      (_) async => const Right([
        CourseSummary(
          classroom: ClassroomSummary(
            id: 'room-6b',
            schoolLevelId: 'l',
            name: '6e B',
            capacity: 40,
            totalCount: 0,
            femaleCount: 0,
            maleCount: 0,
          ),
          courses: [CourseRef(id: 'physique-6b', label: 'Physique')],
        ),
      ]),
    );
  });

  test(
    'les séances, les entrées des cours du prof, leurs programmes',
    () async {
      when(() => journal.entriesOfCours(any())).thenAnswer(
        (_) async => Right([
          entryOf(
            coursId: 'maths-7a',
            date: wednesday,
            slot: 's1',
            chapitreId: 'ch-b',
          ),
          entryOf(coursId: 'physique-6b', date: wednesday, slot: 's3'),
        ]),
      );
      when(
        () => programme.loadProgramme('physique-6b'),
      ).thenAnswer((_) async => const Left(StorageFailure('ko')));
      when(() => programme.loadProgramme('maths-7a')).thenAnswer(
        (_) async => const Right(
          Programme(
            coursId: 'maths-7a',
            chapitres: [
              ProgrammeChapitre(
                chapitre: Chapitre(
                  id: 'ch-a',
                  coursId: 'maths-7a',
                  ordre: 0,
                  titre: 'A',
                ),
              ),
              ProgrammeChapitre(
                chapitre: Chapitre(
                  id: 'ch-b',
                  coursId: 'maths-7a',
                  ordre: 5,
                  titre: 'B',
                ),
              ),
            ],
          ),
        ),
      );

      final sources = (await load(
        year,
      )).getOrElse(() => throw StateError('échec'));

      final queried =
          verify(() => journal.entriesOfCours(captureAny())).captured.single
              as Set<String>;
      expect(queried, {'maths-7a', 'physique-6b'});
      expect(sources.chapters['ch-b']?.number, 2);
      // Rien n'est encore en cours : le premier qui reste à voir.
      expect(sources.planned['maths-7a']?.title, 'A');
      expect(sources.courses['physique-6b']?.subjectLabel, 'Physique');
      expect(sources.classOrder, ['room-6b']);
      expect(sources.rule.requiresEvaluation(DateTime(2027, 2)), isTrue);
    },
  );

  test('un emploi du temps illisible fait échouer la page', () async {
    when(
      () => schedule.getMyTimetable('ay'),
    ).thenAnswer((_) async => const Left(StorageFailure('ko')));

    expect((await load(year)).isLeft(), isTrue);
    verifyNever(() => journal.entriesOfCours(any()));
  });

  test('des cours illisibles ne font pas échouer la page', () async {
    when(
      () => courses.getMyCourses(),
    ).thenAnswer((_) async => const Left(StorageFailure('ko')));
    when(
      () => journal.entriesOfCours(any()),
    ).thenAnswer((_) async => const Right([]));
    when(
      () => programme.loadProgramme(any()),
    ).thenAnswer((_) async => const Left(StorageFailure('ko')));

    final result = await load(year);

    expect(result.isRight(), isTrue);
  });

  test('« Mes cours » prime sur les chapitres du cours', () async {
    when(
      () => journal.entriesOfCours(any()),
    ).thenAnswer((_) async => const Right([]));
    when(
      () => programme.loadProgramme('physique-6b'),
    ).thenAnswer((_) async => const Left(StorageFailure('ko')));
    const ref = JournalChapterRef(
      id: 'ch-a',
      number: 4,
      title: 'Fractions',
      lessons: [JournalLessonRef(id: 'l1', title: 'Découvrir')],
    );
    final withLessons = LoadJournalSourcesUseCase(
      schedule: schedule,
      courses: courses,
      journal: journal,
      programme: programme,
      classOrder: () async => const [],
      evaluationRequiredFrom: () async => null,
      lessons: () async => {
        'maths-7a': (chapters: {'ch-a': ref}, planned: ref),
      },
    );
    final sources = (await withLessons(year)).fold((_) => null, (s) => s)!;
    expect(sources.chapters['ch-a'], ref);
    expect(sources.planned['maths-7a'], ref);
    verifyNever(() => programme.loadProgramme('maths-7a'));
  });
}
