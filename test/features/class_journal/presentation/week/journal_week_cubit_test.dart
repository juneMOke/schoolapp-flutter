import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_lesson.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_fields.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_status.dart';
import 'package:school_app_flutter/features/class_journal/domain/usecases/journal_entry_use_cases.dart';
import 'package:school_app_flutter/features/class_journal/presentation/bloc/journal_change_source.dart';
import 'package:school_app_flutter/features/class_journal/presentation/bloc/journal_week_cubit.dart';

import 'journal_week_bench.dart';

class _Source extends Mock implements JournalChangeSource {}

void main() {
  late JournalWeekBench bench;
  late JournalWeekCubit cubit;

  setUp(() {
    bench = JournalWeekBench();
    cubit = bench.cubit();
  });
  tearDown(() => cubit.close());

  Future<void> start() => cubit.start(JournalWeekBench.year);

  test('s\'ouvre sur aujourd\'hui, la séance en cours en avant', () async {
    await start();

    expect(cubit.state.selected, JournalWeekBench.wednesday);
    expect(cubit.state.day!.lines.map((l) => l.status), [
      JournalStatus.filled,
      JournalStatus.inProgress,
    ]);
    expect(cubit.state.focus?.coursId, k7B);
    expect(cubit.state.week!.days, hasLength(6));
    expect(cubit.state.week!.days[1].lines.last.status, JournalStatus.missing);
  });

  test('le dimanche, le journal s\'ouvre sur le lundi qui vient', () async {
    bench.instant = DateTime.utc(2026, 10, 18, 9);
    await cubit.close();
    cubit = bench.cubit();
    await start();

    expect(cubit.state.selected, DateTime(2026, 10, 19));
    expect(cubit.state.weeksAway, 0);
  });

  test('une semaine d\'avance, cinq passées', () async {
    await start();

    cubit.shiftWeek(1);
    expect(cubit.state.selected, DateTime(2026, 10, 19));
    expect(cubit.canGoForward, isFalse);
    cubit.shiftWeek(1);
    expect(cubit.state.selected, DateTime(2026, 10, 19));

    cubit.shiftWeek(-1);
    expect(cubit.state.selected, JournalWeekBench.wednesday);
    for (var i = 0; i < 9; i++) {
      cubit.shiftWeek(-1);
    }
    expect(cubit.state.weeksAway, -5);
  });

  test('une adresse trop lointaine s\'arrête à la semaine d\'avance', () async {
    await start();
    cubit.select(DateTime(2026, 10, 28));
    expect(cubit.state.selected, DateTime(2026, 10, 19));
  });

  test('changer de jour ne relit rien', () async {
    await start();
    final reads = bench.reads;

    cubit
      ..select(DateTime(2026, 10, 13))
      ..shiftWeek(-1);

    expect(bench.reads, reads);
    expect(cubit.state.week, isNotNull);
  });

  test('« Remplir » écrit le chapitre au programme ; « Annuler » rend la '
      'séance vide', () async {
    await start();
    final line = cubit.state.focus!;
    final id = line.idOn(cubit.state.selected);

    expect(await cubit.fill(line), 'Proportionnalité');
    expect(cubit.state.day!.isComplete, isTrue);
    expect(cubit.state.filled?.$1, id);
    expect(bench.journal.saved.single.chapitreId, 'ch-7b');
    expect(bench.journal.saved.single.fields.contenu, 'Proportionnalité');

    await cubit.undoFill(id);
    expect(cubit.state.lineOf(id)!.isBlank, isTrue);
    expect(cubit.state.focus?.coursId, k7B);
  });

  test(
    '« Remplir » cite la leçon à faire, et relit où en est la classe',
    () async {
      bench.lessons = lessonsOf7B;
      final cubit = bench.cubit();
      addTearDown(cubit.close);
      await cubit.start(JournalWeekBench.year);
      final reads = bench.reads;
      final line = cubit.state.day!.lines.firstWhere((l) => l.coursId == k7B);
      expect(await cubit.fill(line), 'Proportionnalité');
      expect(bench.journal.saved.single.lesson, const JournalLesson('l2'));
      await pumpEventQueue();
      expect(bench.reads, greaterThan(reads));
      await cubit.undoFill(line.idOn(JournalWeekBench.wednesday));
      expect(bench.journal.saved.last.lesson, isNull);
      expect(bench.journal.saved.last.isBlank, isTrue);
    },
  );

  test('« Annuler » ne touche pas une séance retouchée depuis', () async {
    await start();
    final line = cubit.state.focus!;
    final id = line.idOn(cubit.state.selected);
    await cubit.fill(line);
    await cubit.save(
      line.keyOn(cubit.state.selected),
      fields: const JournalFields(objectif: 'À moi', contenu: 'C'),
      chapitreId: 'ch-7b',
    );

    await cubit.undoFill(id);

    expect(cubit.state.lineOf(id)!.entry!.fields.objectif, 'À moi');
  });

  test('un refus d\'écriture se dit, la page reste', () async {
    await start();
    bench.journal.refusal = const StorageFailure('disque plein');

    expect(await cubit.fill(cubit.state.focus!), isNull);
    expect(cubit.state.saveFailed, isTrue);
    expect(cubit.state.saving, isFalse);
    expect(cubit.state.status, JournalWeekStatus.ready);
  });

  test('une lecture partie avant une écriture ne l\'efface pas', () async {
    await start();
    final gate = Completer<void>();
    final slow = JournalWeekCubit(
      load: (year) async {
        final read = await bench.load(year);
        if (bench.reads == 2) await gate.future;
        return read;
      },
      prefill: bench.prefill,
      save: SaveJournalEntryUseCase(bench.journal),
      clock: () => bench.instant,
    );
    addTearDown(slow.close);
    bench.reads = 0;
    await slow.start(JournalWeekBench.year);
    final id = slow.state.focus!.idOn(slow.state.selected);

    final refreshing = slow.refresh();
    await slow.fill(slow.state.focus!);
    gate.complete();
    await refreshing;

    expect(slow.state.lineOf(id)!.isBlank, isFalse);
    expect(bench.reads, 3);
  });

  test('un échec de lecture se dit, puis se réessaie', () async {
    bench.failure = const StorageFailure('ko');
    await start();
    expect(cubit.state.status, JournalWeekStatus.failure);

    bench.failure = null;
    await cubit.refresh();
    expect(cubit.state.status, JournalWeekStatus.ready);

    // Une page affichée survit à une relecture en échec.
    bench.failure = const StorageFailure('ko');
    await cubit.refresh();
    expect(cubit.state.status, JournalWeekStatus.ready);
  });

  test('une séance inconnue dans l\'adresse n\'ouvre rien', () async {
    cubit.openSeance('inconnue');
    expect(cubit.state.seanceId, 'inconnue');
    await start();
    expect(cubit.state.seanceId, isNull);
  });

  test('une séance demandée attend la fin de la première descente', () async {
    final pulled = Completer<void>();
    final source = _Source();
    when(() => source.watch(any())).thenReturn(() {});
    when(source.pull).thenAnswer((_) => pulled.future);
    final first = bench.cubit(source: source);
    addTearDown(first.close);
    final day = DateTime(2026, 10, 13);
    bench.withCourses = false;
    first
      ..select(day)
      ..openSeance(JournalWeekBench.id(k8A, day, slot(2)));
    await first.start(JournalWeekBench.year);
    expect(first.state.seance, isNull);

    bench.withCourses = true;
    pulled.complete();
    await pumpEventQueue();
    expect(first.state.seance?.coursId, k8A);
  });

  test('un jour et une séance demandés avant la lecture s\'ouvrent', () async {
    final day = DateTime(2026, 10, 13);
    final id = JournalWeekBench.id(k8A, day, slot(2));
    cubit
      ..select(day)
      ..openSeance(id);
    await start();

    expect(cubit.state.seance?.coursId, k8A);
  });
}
