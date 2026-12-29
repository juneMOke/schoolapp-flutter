import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/pull_coordinator.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/timetable_editor.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/copy_source.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/class_timetable_cubit.dart';

import 'support/live_timetable.dart';
import 'support/timetable_samples.dart';

void main() {
  late LiveTimetable live;
  setUp(() => live = LiveTimetable());

  Future<ClassTimetableCubit> open(String id) async {
    final cubit = await live.opened(id);
    addTearDown(cubit.close);
    return cubit;
  }

  bool shownDraft(ClassTimetableCubit cubit, String id) =>
      cubit.state.options.singleWhere((o) => o.classroomId == id).hasDraft;

  CellChange tuesday(int slot, int course) => CellChange(
    Weekday.tue,
    sampleSlots[slot],
    live.views['8b']!.programme[course],
  );

  CopySource from7b() => CopySource(
    classroom: sampleClasses[1],
    isDraft: false,
    cells: cells7b(),
    branchByCours: {
      for (final c in sampleProgramme('7b')) c.coursId: c.branchId,
    },
  );

  group('« Annuler » (ET14)', () {
    test('chaque pas ramène exactement l’état d’avant', () async {
      final cubit = await open('8b');
      final states = [live.placed('8b')];
      final gestures = [
        [tuesday(0, 1)],
        [tuesday(0, 2)],
        // Un échange, puis une case libérée.
        [tuesday(0, 1), tuesday(2, 2)],
        [CellChange(Weekday.tue, sampleSlots[0], null)],
      ];
      for (final gesture in gestures) {
        await cubit.setCells(gesture);
        states.add(live.placed('8b'));
      }
      expect(states.map((s) => s.join()).toSet(), hasLength(5));
      for (final before in states.reversed.skip(1)) {
        expect((await cubit.undo()).isRight(), isTrue);
        expect(live.placed('8b'), before);
      }
      expect(cubit.state.undoDepth, 0);
    });

    test('un autre brouillon a remplacé celui-ci : rien à défaire', () async {
      final cubit = await open('8b');
      await cubit.setCells([tuesday(0, 1)]);
      expect(cubit.state.undoDepth, 1);
      live.views['8b'] = redraft(live.views['8b']!, draftId: 'autre');
      await cubit.reloadView();
      expect(cubit.state.undoDepth, 0);
      final before = live.placed('8b');
      expect((await cubit.undo()).isLeft(), isTrue);
      expect(live.placed('8b'), before);
    });

    test('le brouillon commencé ici prend l’id du serveur : les pas '
        'restent', () async {
      final cubit = await open('7a');
      await cubit.startDraft();
      final course = live.views['7a']!.programme[1];
      await cubit.setCells([CellChange(Weekday.sat, sampleSlots[4], course)]);
      live.views['7a'] = redraft(live.views['7a']!, draftId: 'canonique');
      await cubit.reloadView();
      expect(cubit.state.undoDepth, 1);
      expect((await cubit.undo()).isRight(), isTrue);
    });
  });

  group('copier', () {
    test('sans brouillon, il commence, puis reçoit toute la grille, en un '
        'seul pas', () async {
      final cubit = await open('7a');
      expect((await cubit.copyFrom(from7b())).isRight(), isTrue);
      final (id, changes) = live.saved.single;
      expect(id, '7a');
      expect(changes, hasLength(Weekday.values.length * sampleSlots.length));
      expect(cubit.state.view!.hasDraft, isTrue);
      expect(cubit.state.undoDepth, 1);
    });

    test('la classe change pendant que le brouillon commence : rien ne '
        's’écrit dans l’autre', () async {
      final cubit = await open('7a');
      final gate = live.hold = Completer<void>();
      final copying = cubit.copyFrom(from7b());
      await cubit.selectClass('8b');
      gate.complete();
      expect((await copying).isLeft(), isTrue);
      expect(live.saved, isEmpty);
      expect(cubit.state.classroomId, '8b');
    });

    test(
      'le brouillon ne commence pas : la copie le dit, sans écrire',
      () async {
        final cubit = await open('7a');
        when(
          () => live.editor.start(any()),
        ).thenAnswer((_) async => const Left(StorageFailure()));
        expect((await cubit.copyFrom(from7b())).isLeft(), isTrue);
        expect(live.saved, isEmpty);
      },
    );
  });

  group('reprendre les gestes d’un brouillon clos', () {
    setUp(() {
      final view = live.views['7a']!;
      ClassTimetableCell refused(String slot, String? cours) =>
          ClassTimetableCell(
            id: 'r$slot',
            classroomId: '7a',
            classroomLabel: '',
            status: TimetableCellStatus.draft,
            draftId: 'clos',
            day: Weekday.sat,
            slotId: slot,
            range: view.published.first.range,
            coursId: cours,
          );
      live.views['7a'] = redraft(
        view,
        draftId: null,
        ended: [
          refused('s3', '7a-fr'),
          refused('s4', null),
          refused('s5', 'sorti'),
        ],
      );
    });

    test('un brouillon commence, les gestes y sont rejoués, puis '
        'effacés', () async {
      final cubit = await open('7a');
      expect((await cubit.resumeEnded()).isRight(), isTrue);
      final (id, changes) = live.saved.single;
      expect(id, '7a');
      // Un cours sorti du programme ne se rejoue pas en « libérer ».
      expect(
        [for (final c in changes) (c.slot.id, c.course?.coursId)],
        [('s3', '7a-fr'), ('s4', null)],
      );
      verify(() => live.reader.discard(any())).called(1);
      expect(cubit.state.view!.ended, isEmpty);
    });

    test('la classe change entre-temps : rien dans l’autre, rien '
        'd’effacé', () async {
      final cubit = await open('7a');
      final gate = live.hold = Completer<void>();
      final resuming = cubit.resumeEnded();
      await cubit.selectClass('8b');
      gate.complete();
      expect((await resuming).isLeft(), isTrue);
      expect(live.saved, isEmpty);
      verifyNever(() => live.reader.discard(any()));
    });

    test('la reprise échoue : les gestes restent à reprendre', () async {
      final cubit = await open('7a');
      when(
        () => live.editor.setCells(any(), any()),
      ).thenAnswer((_) async => const Left(StorageFailure()));
      expect((await cubit.resumeEnded()).isLeft(), isTrue);
      verifyNever(() => live.reader.discard(any()));
      expect(cubit.state.view!.ended, hasLength(3));
    });
  });

  test('après publication, le point d’état de la classe suit, et la pile est '
      'vide', () async {
    final cubit = await open('8b');
    await cubit.setCells([tuesday(0, 1)]);
    expect(shownDraft(cubit, '8b'), isTrue);
    expect((await cubit.publish()).isRight(), isTrue);
    expect(shownDraft(cubit, '8b'), isFalse);
    expect(cubit.state.selected!.isPublished, isTrue);
    expect(cubit.state.view!.hasDraft, isFalse);
    expect(cubit.state.undoDepth, 0);
    expect(cubit.state.busy, isFalse);
  });

  group('la fin d’un envoi', () {
    ClassTimetableView pending(bool waits) =>
        redraft(live.views['8b']!, draftId: 'draft', hasPending: waits);

    test('relit la classe qui attendait : « Publier » se libère', () async {
      live.views['8b'] = pending(true);
      final cubit = await open('8b');
      expect(cubit.state.view!.hasPending, isTrue);
      live.views['8b'] = pending(false);
      live.flushed!();
      await pumpEventQueue();
      expect(cubit.state.view!.hasPending, isFalse);
    });

    test('rien n’attendait : aucune relecture', () async {
      await open('8b');
      clearInteractions(live.reader);
      live.flushed!();
      await pumpEventQueue();
      verifyNever(() => live.reader.load(any()));
    });

    test('pendant un geste, la relecture attend sa fin', () async {
      final cubit = await open('8b');
      final gate = live.hold = Completer<void>();
      final placing = cubit.setCells([tuesday(0, 1)]);
      await pumpEventQueue();
      clearInteractions(live.reader);
      live.flushed!();
      await pumpEventQueue();
      verifyNever(() => live.reader.load(any()));
      gate.complete();
      await placing;
      await pumpEventQueue();
      verify(() => live.reader.load(any())).called(2);
    });

    test('l’écran fermé n’écoute plus', () async {
      final cubit = await live.opened('8b');
      await cubit.close();
      expect(live.flushed, isNull);
    });
  });

  test('deux lectures croisées : la dernière demandée est la dernière '
      'montrée', () async {
    final cubit = await open('8b');
    final slow = Completer<ClassTimetableView>();
    final stale = live.views['8b']!;
    when(() => live.reader.load(any())).thenAnswer((_) => slow.future);
    final first = cubit.reloadView();
    await pumpEventQueue();
    final fresh = redraft(stale, draftId: 'draft', draft: const []);
    when(() => live.reader.load(any())).thenAnswer((_) async => fresh);
    final second = cubit.reloadView();
    slow.complete(stale);
    await Future.wait([first, second]);
    expect(cubit.state.view, fresh);
  });

  group('mémoire et premier accès', () {
    test('une classe inconnue n’efface pas la dernière', () async {
      final cubit = await open('8b');
      verify(() => live.memory.write('8b')).called(1);
      await cubit.selectClass('partie');
      verifyNever(() => live.memory.write('partie'));
      expect(cubit.state.classroomId, isNull);
    });

    test('un cycle sans classe reste vide après F5', () async {
      when(() => live.memory.read()).thenAnswer((_) async => '8b');
      final cubit = live.cubit();
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state.classroomId, '8b');
      await cubit.selectClass(null);
      await cubit.load(pull: true);
      expect(cubit.state.classroomId, isNull);
    });

    test('des classes, mais jamais d’emploi du temps tiré : hors ligne, '
        'l’échec se dit', () async {
      when(() => live.reader.everPulled()).thenAnswer((_) async => false);
      when(
        () => live.coordinator.pullSubset(any()),
      ).thenAnswer((_) async => const PullRunReport(offline: true));
      final cubit = live.cubit();
      addTearDown(cubit.close);
      await cubit.load(pull: true);
      expect(cubit.state.failure, isA<NetworkFailure>());

      when(() => live.reader.everPulled()).thenAnswer((_) async => true);
      await cubit.load(pull: true);
      expect(cubit.state.status, ClassTimetableStatus.ready);
    });
  });

  test('le jour a changé : la classe se relit, une fois', () async {
    final cubit = await open('8b');
    clearInteractions(live.reader);
    await cubit.followDay();
    verifyNever(() => live.reader.load(any()));
    live.today = DateTime.utc(2026, 12, 28);
    await cubit.followDay();
    await cubit.followDay();
    verify(() => live.reader.load(any())).called(1);
  });
}
