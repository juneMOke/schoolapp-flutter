import 'package:school_app_flutter/features/classes/data/repositories/offline/classroom_pull_repository_impl.dart';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/pull_coordinator.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/timetable_editor.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/timetable_printer.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/offline/sync_meta_dao.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/class_timetable_reader.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/class_timetable_cubit.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/timetable_class_memory.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:school_app_flutter/features/school_calendar/data/sync/calendar_pullers.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../../../core/offline/offline_full_test_db.dart';
import 'support/timetable_samples.dart';

void main() {
  setUpAll(() {
    registerFallbackValue(<String>{});
    registerFallbackValue(
      const ClassTimetableView(
        classroom: TimetableClassOption(
          classroomId: '',
          name: '',
          cycleCode: '',
          cycleName: '',
          levelCode: '',
          levelName: '',
        ),
        grid: null,
        slots: [],
        header: null,
        published: [],
        draft: [],
        programme: [],
        othersKnown: false,
      ),
    );
  });

  late Database db;
  setUp(() async => db = await openFullOfflineDb());
  tearDown(() => db.close());

  test('une classe inconnue dans l’adresse ne laisse pas un chargement sans '
      'fin : l’adresse se corrige', () async {
    final cubit = ClassTimetableCubit(
      ClassTimetableReader(db, SyncMetaDao(db), schoolId: () => 's'),
      schoolToday: () => DateTime.utc(2026, 10, 1),
    );
    await cubit.load();
    await cubit.selectClass('fermee');
    expect(cubit.state.status, ClassTimetableStatus.ready);
    expect(cubit.state.classroomId, isNull);
    expect(cubit.state.view, isNull);
    await cubit.close();
  });

  test('changer de classe garde la semaine choisie', () async {
    final cubit = ClassTimetableCubit(
      ClassTimetableReader(db, SyncMetaDao(db), schoolId: () => 's'),
      schoolToday: () => DateTime.utc(2026, 10, 1),
    );
    await cubit.load();
    await cubit.setWeek(DateTime.utc(2026, 10, 14));
    await cubit.selectClass('autre');
    expect(cubit.state.week, DateTime.utc(2026, 10, 12));
    await cubit.close();
  });

  test('une version dépassée : l’en-tête est re-tiré, puis la pièce repart '
      'une fois avec la version courante', () async {
    final reader = _Reader();
    final printer = _Printer();
    final coordinator = _Coordinator();
    const option = TimetableClassOption(
      classroomId: 'c7a',
      name: '7e A',
      cycleCode: 'SEC',
      cycleName: 'Sec',
      levelCode: 'L7',
      levelName: '7e',
    );
    ClassTimetableView viewAt(int version) => ClassTimetableView(
      classroom: option,
      grid: null,
      slots: const [],
      header: ClassTimetableHeader(
        id: 'h',
        classroomId: 'c7a',
        academicYearId: 'y',
        revision: 1,
        publishedVersion: version,
      ),
      published: const [],
      draft: const [],
      programme: const [],
      othersKnown: true,
    );
    var version = 3;
    when(() => reader.classOptions()).thenAnswer((_) async => [option]);
    when(() => reader.cycles()).thenAnswer((_) async => const []);
    when(() => reader.everPulled()).thenAnswer((_) async => true);
    when(() => reader.load(option)).thenAnswer((_) async => viewAt(version));
    when(() => coordinator.pullSubset(any())).thenAnswer((_) async {
      version = 4;
      return const PullRunReport();
    });
    final document = PrintableDocument(
      bytes: Uint8List.fromList(const [1]),
      fileName: 'ET.pdf',
    );
    when(() => printer.print(any())).thenAnswer(
      (i) async =>
          (i.positionalArguments.single as ClassTimetableView)
                  .header!
                  .publishedVersion ==
              3
          ? const Left(TimetableRefusalFailure('TIMETABLE_VERSION_CHANGED'))
          : Right(document),
    );
    final cubit = ClassTimetableCubit(
      reader,
      printer: printer,
      coordinator: coordinator,
      schoolToday: () => DateTime.utc(2026, 10, 1),
    );
    await cubit.load();
    await cubit.selectClass('c7a');
    final result = await cubit.printPublished();
    expect(result, Right<Failure, PrintableDocument>(document));
    verify(() => printer.print(any())).called(2);
    expect(cubit.state.busy, isFalse);
    await cubit.close();
  });

  group('la classe et ses gestes', () {
    late _Reader reader;
    late _Memory memory;
    late _Editor editor;
    final view = draft8b();

    setUp(() {
      registerFallbackValue(<CellChange>[]);
      registerFallbackValue(sampleClasses.first);
      reader = _Reader();
      memory = _Memory();
      editor = _Editor();
      when(() => reader.classOptions()).thenAnswer((_) async => sampleClasses);
      when(() => reader.cycles()).thenAnswer((_) async => sampleCycles);
      when(() => reader.everPulled()).thenAnswer((_) async => true);
      when(() => reader.load(any())).thenAnswer((_) async => view);
      when(() => memory.read()).thenAnswer((_) async => null);
      when(() => memory.write(any())).thenAnswer((_) async {});
      when(
        () => editor.setCells(any(), any()),
      ).thenAnswer((_) async => const Right(unit));
    });

    ClassTimetableCubit cubitOf({PullCoordinator? coordinator}) {
      final cubit = ClassTimetableCubit(
        reader,
        memory: memory,
        editor: editor,
        coordinator: coordinator,
        schoolToday: () => DateTime.utc(2026, 12, 27),
      );
      addTearDown(cubit.close);
      return cubit;
    }

    test('la dernière classe consultée se rouvre ; une classe disparue '
        'non', () async {
      when(() => memory.read()).thenAnswer((_) async => '8b');
      final cubit = cubitOf();
      await cubit.load();
      expect(cubit.state.classroomId, '8b');
      expect(cubit.state.view, view);

      when(() => memory.read()).thenAnswer((_) async => 'partie');
      final other = cubitOf();
      await other.load();
      expect(other.state.classroomId, isNull);
    });

    test('choisir une classe la retient', () async {
      final cubit = cubitOf();
      await cubit.load();
      await cubit.selectClass('8b');
      verify(() => memory.write('8b')).called(1);
    });

    test('la pile garde 30 gestes, pas 31 (ET14)', () async {
      final cubit = cubitOf();
      await cubit.load();
      await cubit.selectClass('8b');
      for (var i = 0; i < 31; i++) {
        await cubit.setCells([
          CellChange(Weekday.tue, sampleSlots[0], view.programme[1]),
        ]);
      }
      expect(cubit.state.undoDepth, 30);
      for (var i = 0; i < 30; i++) {
        expect((await cubit.undo()).isRight(), isTrue);
      }
      expect(cubit.state.undoDepth, 0);
      expect((await cubit.undo()).isLeft(), isTrue);
      // Chaque retour est un geste ordinaire : 31 poses, 30 libérations.
      verify(() => editor.setCells(any(), any())).called(61);
    });

    test('un retour en échec reste à refaire', () async {
      final cubit = cubitOf();
      await cubit.load();
      await cubit.selectClass('8b');
      await cubit.setCells([
        CellChange(Weekday.tue, sampleSlots[0], view.programme[1]),
      ]);
      when(
        () => editor.setCells(any(), any()),
      ).thenAnswer((_) async => const Left(StorageFailure()));
      await cubit.undo();
      expect(cubit.state.undoDepth, 1);
    });

    test('à l’ouverture, le calendrier de l’école est tiré aussi, et son '
        'échec ne masque pas les classes', () async {
      final coordinator = _Coordinator();
      final pulled = <String>{};
      when(() => coordinator.pullSubset(any())).thenAnswer((i) async {
        final asked = i.positionalArguments.single as Set<String>;
        pulled.addAll(asked);
        return PullRunReport(
          failed: asked.contains(kCalendarCalendarsResource) ? 1 : 0,
        );
      });
      final cubit = cubitOf(coordinator: coordinator);
      await cubit.load(pull: true);
      expect(
        pulled,
        containsAll([
          kCalendarFrameworkResource,
          kCalendarCalendarsResource,
          kCalendarEventsResource,
        ]),
      );
      expect(cubit.state.status, ClassTimetableStatus.ready);

      // Pas de classe : c'est l'emploi du temps qui parle, pas le calendrier.
      when(() => reader.classOptions()).thenAnswer((_) async => const []);
      await cubit.load(pull: true);
      expect(cubit.state.status, ClassTimetableStatus.ready);
    });

    test('première ouverture : les horaires arrivés avant les classes, '
        'l’écran va chercher les classes', () async {
      final coordinator = _Coordinator();
      var arrived = false;
      var refused = true;
      when(() => coordinator.pullSubset(any())).thenAnswer((i) async {
        final asked = i.positionalArguments.single as Set<String>;
        if (!asked.contains(kClassroomsResource)) return const PullRunReport();
        if (refused) return const PullRunReport(failed: 1);
        arrived = true;
        return const PullRunReport();
      });
      when(
        () => reader.classOptions(),
      ).thenAnswer((_) async => arrived ? sampleClasses : const []);
      final cubit = cubitOf(coordinator: coordinator);
      await cubit.load(pull: true);
      expect(cubit.state.status, ClassTimetableStatus.failure);

      refused = false;
      await cubit.load(pull: true);
      expect(cubit.state.status, ClassTimetableStatus.ready);
      expect(cubit.state.options, sampleClasses);
    });

    test('rien en local et tirage refusé : l’échec se dit, sinon la liste '
        'locale suffit', () async {
      final coordinator = _Coordinator();
      when(
        () => coordinator.pullSubset(any()),
      ).thenAnswer((_) async => const PullRunReport(offline: true));
      when(() => reader.classOptions()).thenAnswer((_) async => const []);
      final cubit = cubitOf(coordinator: coordinator);
      await cubit.load(pull: true);
      expect(cubit.state.status, ClassTimetableStatus.failure);
      expect(cubit.state.failure, isA<NetworkFailure>());

      when(() => reader.classOptions()).thenAnswer((_) async => sampleClasses);
      await cubit.load(pull: true);
      expect(cubit.state.status, ClassTimetableStatus.ready);
    });
  });
}

class _Memory extends Mock implements TimetableClassMemory {}

class _Editor extends Mock implements TimetableEditor {}

class _Reader extends Mock implements ClassTimetableReader {}

class _Printer extends Mock implements TimetablePrinter {}

class _Coordinator extends Mock implements PullCoordinator {}
