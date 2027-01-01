import 'dart:async';
import 'dart:ui' show PointerDeviceKind;

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/gestures.dart' show kLongPressTimeout;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/class_calendar_reader.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/timetable_editor.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:school_app_flutter/features/schedule/domain/services/slot_overlap.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/class_timetable_cubit.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/popins/session_popin.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/popins/slot_popin.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/suspended_slot.dart';
import 'package:school_app_flutter/features/schedule/presentation/widgets/schedule_week_grid.dart';

import '../../../../helpers/capture_bench.dart';
import 'support/live_timetable.dart' show redraft;
import 'support/timetable_bench.dart';
import 'support/timetable_samples.dart';

void main() {
  /// Un texte de la grille, pas de la réserve ni de la popin.
  Finder inGrid(String text) => find.descendant(
    of: find.byType(ScheduleWeekGrid),
    matching: find.text(text),
  );

  Future<MockTimetableCubit> open(
    WidgetTester tester,
    ClassTimetableState state, {
    Size size = const Size(1280, 1800),
    DateTime? now,
  }) async {
    final cubit = timetableCubit(state);
    await CaptureBench.pump(
      tester,
      timetableScreen(cubit, now: now),
      size: size,
    );
    await tester.pumpAndSettle();
    return cubit;
  }

  bool enabled(WidgetTester tester, String label) =>
      tester
          .widget<ButtonStyleButton>(
            find
                .ancestor(
                  of: find.text(label).last,
                  matching: find.bySubtype<ButtonStyleButton>(),
                )
                .first,
          )
          .onPressed !=
      null;

  group('publier', () {
    testWidgets('un brouillon vide attend une séance, sans « aucun '
        'conflit »', (tester) async {
      await open(tester, sampleState(draft8b(week: const [])));
      await tester.tap(find.text('Publier').last);
      await tester.pumpAndSettle();
      expect(find.textContaining('Aucun conflit'), findsNothing);
      expect(enabled(tester, 'Publier'), isFalse);
      await CaptureBench.shoot(tester, 'publier-vide');
    });

    testWidgets('autres classes inconnues : le contrôle est indisponible, '
        'jamais « 0 conflit »', (tester) async {
      await open(tester, sampleState(draft8b(othersKnown: false)));
      expect(find.text('contrôle indisponible'), findsOneWidget);
      expect(find.text('—'), findsWidgets);
      await tester.tap(find.text('Publier').last);
      await tester.pumpAndSettle();
      expect(find.textContaining('Aucun conflit'), findsNothing);
      expect(enabled(tester, 'Publier'), isFalse);
      await CaptureBench.shoot(tester, 'publier-inconnu');
    });

    testWidgets('l’envoi se finit sous la popin ouverte : « Publier » se '
        'libère', (tester) async {
      final cubit = timetableCubit(sampleState(draft8b(pending: true)));
      final states = StreamController<ClassTimetableState>.broadcast();
      addTearDown(states.close);
      whenListen(cubit, states.stream, initialState: cubit.state);
      await CaptureBench.pump(
        tester,
        timetableScreen(cubit),
        size: const Size(1280, 1800),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Publier').last);
      await tester.pumpAndSettle();
      expect(enabled(tester, 'Publier'), isFalse);
      states.add(sampleState(draft8b()));
      await tester.pumpAndSettle();
      expect(enabled(tester, 'Publier'), isTrue);
    });
  });

  group('une case refusée', () {
    ClassTimetableState state(RecordSyncState sync) {
      final view = draft8b();
      final first = view.draft.first;
      return sampleState(
        redraft(
          view,
          draftId: 'draft',
          draft: [
            ClassTimetableCell(
              id: first.id,
              classroomId: first.classroomId,
              classroomLabel: first.classroomLabel,
              status: first.status,
              draftId: first.draftId,
              day: first.day,
              slotId: first.slotId,
              range: first.range,
              coursId: first.coursId,
              teacherId: first.teacherId,
              subjectLabel: first.subjectLabel,
              teacherLabel: first.teacherLabel,
              syncState: sync,
            ),
            ...view.draft.skip(1),
          ],
        ),
      );
    }

    testWidgets('refusée, reposer le même cours la renvoie', (tester) async {
      final cubit = await open(tester, state(RecordSyncState.failed));
      await tester.tap(inGrid('Mathématiques').first);
      await tester.pumpAndSettle();
      expect(find.byType(SlotPopin), findsOneWidget);
      await tester.tap(find.text('Mathématiques').last);
      await tester.pumpAndSettle();
      final changes =
          verify(() => cubit.setCells(captureAny())).captured.single
              as List<CellChange>;
      expect(changes.single.course?.branchLabel, 'Mathématiques');
    });

    testWidgets('acceptée, la reposer n’est pas un geste', (tester) async {
      final cubit = await open(tester, state(RecordSyncState.synced));
      await tester.tap(inGrid('Mathématiques').first);
      await tester.pumpAndSettle();
      expect(find.byType(SlotPopin), findsOneWidget);
      await tester.tap(find.text('Mathématiques').last);
      await tester.pumpAndSettle();
      verifyNever(() => cubit.setCells(any()));
    });
  });

  group('« Réessayer » après un échec', () {
    Future<MockTimetableCubit> failed(WidgetTester tester) async {
      final cubit = await open(tester, sampleState(draft8b()));
      when(
        () => cubit.setCells(any()),
      ).thenAnswer((_) async => const Left(StorageFailure()));
      await tester.tap(find.byIcon(Icons.add).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Anglais').last);
      await tester.pumpAndSettle();
      verify(() => cubit.setCells(any())).called(1);
      return cubit;
    }

    testWidgets('rejoue sur la même classe, et un second échec se '
        'dit', (tester) async {
      final cubit = await failed(tester);
      await tester.tap(find.text('Réessayer'));
      await tester.pumpAndSettle();
      verify(() => cubit.setCells(any())).called(1);
      expect(find.text('Réessayer'), findsOneWidget);
    });

    testWidgets('la classe a changé : rien ne s’y écrit', (tester) async {
      final cubit = await failed(tester);
      when(() => cubit.state).thenReturn(sampleState(published7a()));
      await tester.tap(find.text('Réessayer'));
      await tester.pumpAndSettle();
      verifyNever(() => cubit.setCells(any()));
      expect(find.text('Réessayer'), findsNothing);
    });
  });

  group('le calendrier', () {
    /// L'année va du 7 septembre 2026 au 2 juillet 2027.
    ClassTimetableState on(DateTime monday, ClassCalendarWeek week) {
      final base = sampleState(published7a());
      return ClassTimetableState(
        status: ClassTimetableStatus.ready,
        options: base.options,
        cycles: base.cycles,
        classroomId: '7a',
        view: base.view,
        week: monday,
        currentWeek: week,
        calendar: week,
      );
    }

    // Mardi 10 août 2027, 08:45 à Kinshasa.
    final august = DateTime.utc(2027, 8, 10, 7, 45);
    final monday = DateTime.utc(2027, 8, 9);
    for (final (name, known) in [
      ('hors de l’année, rien n’est « en cours »', true),
      ('sans aucun calendrier, la semaine type fait foi', false),
    ]) {
      testWidgets(name, (tester) async {
        final cubit = timetableCubit(
          on(
            monday,
            ClassCalendarWeek(days: const [], schoolHasCalendar: known),
          ),
        );
        when(() => cubit.thisWeek).thenReturn(monday);
        await CaptureBench.pump(
          tester,
          timetableScreen(cubit, now: august),
          size: const Size(1280, 1800),
        );
        await tester.pumpAndSettle();
        final shown = known ? findsNothing : findsWidgets;
        expect(
          find.textContaining(RegExp('en cours', caseSensitive: false)),
          shown,
        );
      });
    }

    testWidgets('la minute qui passe demande au cubit de suivre le jour', (
      tester,
    ) async {
      final cubit = await open(tester, sampleState(published7a()));
      await tester.pump(const Duration(minutes: 1));
      verify(cubit.followDay).called(1);
    });

    testWidgets('une séance barrée s’ouvre en lecture, dite avec son jour et '
        'son heure', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester, sampleState(published7a()));
      expect(
        find.bySemanticsLabel(
          RegExp('Samedi · 07:30 – 08:20 · Mathématiques.*Héros nationaux'),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byType(SuspendedSlot).first);
      await tester.pumpAndSettle();
      expect(find.byType(SessionPopin), findsOneWidget);
      semantics.dispose();
    });
  });

  testWidgets('à la souris, survoler une séance en conflit nomme la classe', (
    tester,
  ) async {
    await open(
      tester,
      sampleState(
        published7a(
          bookings: const [
            TeacherBooking(
              teacherId: 'kashala',
              day: Weekday.mon,
              range: MinuteRange(450, 500),
              classroomId: '8a',
              classroomLabel: '8e CTEB A',
            ),
          ],
        ),
      ),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(inGrid('Mathématiques').first));
    await tester.pumpAndSettle();
    expect(find.textContaining('Conflit avec 8e CTEB A'), findsOneWidget);
  });

  testWidgets('au doigt, toucher une case en conflit dit avec quelle classe', (
    tester,
  ) async {
    final cell = draft8b().draft.first;
    await open(
      tester,
      sampleState(
        draft8b(
          bookings: [
            TeacherBooking(
              teacherId: cell.teacherId!,
              day: cell.day,
              range: cell.range,
              classroomId: '7c',
              classroomLabel: '7e CTEB C',
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.byIcon(Icons.warning_amber_rounded).last);
    await tester.pumpAndSettle();
    expect(find.byType(SlotPopin), findsOneWidget);
    expect(find.text('Conflit avec 7e CTEB C'), findsOneWidget);
  });

  testWidgets('en vue Jour, un conflit publié se lit sur sa séance', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await open(
      tester,
      sampleState(
        published7a(
          bookings: const [
            TeacherBooking(
              teacherId: 'kashala',
              day: Weekday.mon,
              range: MinuteRange(450, 500),
              classroomId: '8a',
              classroomLabel: '8e CTEB A',
            ),
          ],
        ),
        mode: ClassTimetableMode.day,
        day: Weekday.mon,
      ),
      size: const Size(360, 1800),
    );
    expect(find.text('Conflit avec 8e CTEB A'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('Mathématiques.*Conflit avec 8e CTEB A')),
      findsOneWidget,
    );
    await CaptureBench.shoot(tester, 'jour-conflit');
    semantics.dispose();
  });

  group('glisser', () {
    for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
      final touch = kind == PointerDeviceKind.touch;
      testWidgets(
        'de la réserve à un créneau, ${kind.name}',
        (tester) async {
          final cubit = await open(tester, sampleState(draft8b()));
          final from = tester.getCenter(find.text('Anglais').first);
          final gesture = await tester.startGesture(from, kind: kind);
          if (touch) {
            await tester.pump(
              kLongPressTimeout + const Duration(milliseconds: 9),
            );
          }
          await gesture.moveBy(const Offset(-20, 0));
          await tester.pump();
          await gesture.moveTo(tester.getCenter(find.byIcon(Icons.add).first));
          await tester.pump();
          await gesture.up();
          await tester.pumpAndSettle();
          final changes =
              verify(() => cubit.setCells(captureAny())).captured.single
                  as List<CellChange>;
          expect(changes.single.day, Weekday.tue);
          expect(changes.single.course?.branchLabel, 'Anglais');
        },
        variant: TargetPlatformVariant.only(
          touch ? TargetPlatform.android : TargetPlatform.linux,
        ),
      );
    }
  });

  testWidgets('étroit, l’icône Imprimer s’annonce', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester, sampleState(published7a()), size: const Size(360, 1800));
    expect(find.text('Imprimer'), findsNothing);
    expect(
      tester.getSemantics(find.bySemanticsLabel("Imprimer l'emploi du temps")),
      isSemantics(
        label: "Imprimer l'emploi du temps",
        isButton: true,
        hasTapAction: true,
      ),
    );
    semantics.dispose();
  });
}
