import 'dart:async';
import 'dart:ui' show PointerDeviceKind;

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart' show Right, unit;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/timetable_editor.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:school_app_flutter/features/schedule/domain/services/slot_overlap.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/class_timetable_cubit.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/class_session_chip.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/popins/session_popin.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/popins/slot_popin.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/published_notice.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/states/timetable_skeleton.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/suspended_slot.dart';
import 'package:school_app_flutter/features/schedule/presentation/widgets/schedule_grid_marks.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_hero_parts.dart';

import '../../../../helpers/capture_bench.dart';
import 'support/live_timetable.dart' show redraft;
import 'support/timetable_bench.dart';
import 'support/timetable_samples.dart';

void main() {
  Future<MockTimetableCubit> open(
    WidgetTester tester,
    ClassTimetableState state, {
    Size size = const Size(1280, 1800),
    bool online = true,
    DateTime? now,
  }) async {
    final cubit = timetableCubit(state);
    await CaptureBench.pump(
      tester,
      timetableScreen(cubit, online: online, now: now),
      size: size,
    );
    await tester.pumpAndSettle();
    return cubit;
  }

  group('consultation', () {
    testWidgets('bandeau : trace, heures, dimanche et reprise', (tester) async {
      await open(tester, sampleState(published7a()));
      expect(
        find.text(
          'Salle 12 · Publié le 2 mars 2026 · 09:14 par Mme Mavinga (CP)',
        ),
        findsOneWidget,
      );
      expect(find.text('30 h placées sur 30 h'), findsOneWidget);
      expect(find.text('Dimanche · reprise lundi 11 janvier'), findsOneWidget);
      expect(find.byType(AgendaRing), findsOneWidget);
    });

    testWidgets('un travail en cours ne retire aucun bouton de la barre', (
      tester,
    ) async {
      await open(tester, sampleState(published7a()).copyWith(busy: true));
      // La barre collante a son double : seul celui qu'on touche compte.
      final copy = find.text('Copier…').hitTestable();
      expect(copy, findsOneWidget);
      expect(find.text('Modifier').hitTestable(), findsOneWidget);
      await tester.tap(copy);
      await tester.pumpAndSettle();
      expect(find.text('Copier un emploi du temps'), findsNothing);
    });

    testWidgets('volumes inconnus : ni anneau, ni total, ni conformité '
        '(ET29)', (tester) async {
      await open(tester, sampleState(published7a(hours: false)));
      expect(find.byType(AgendaRing), findsNothing);
      expect(find.text('30 h'), findsOneWidget);
      expect(find.textContaining('sur 30 h'), findsNothing);
      expect(find.textContaining('conforme'), findsNothing);
    });

    testWidgets('la semaine de la reprise, son férié barré et le retour à '
        'cette semaine', (tester) async {
      final cubit = await open(tester, sampleState(published7a()));
      expect(find.text('Semaine du 11 au 16 janvier'), findsWidgets);
      expect(find.text('Reprise des cours'), findsWidgets);
      expect(
        find.textContaining('Jour férié · Héros nationaux'),
        findsOneWidget,
      );
      expect(find.byType(SuspendedSlot), findsNWidgets(6));
      await tester.tap(find.text('Cette semaine').last);
      verify(() => cubit.setWeek(sampleThisWeek)).called(1);
    });

    testWidgets('semaine d’examens et Noël : tous les cours suspendus (ET4)', (
      tester,
    ) async {
      await open(tester, sampleState(published7a(), week: sampleThisWeek));
      expect(
        find.text('Examens · Examens du premier semestre'),
        findsOneWidget,
      );
      expect(find.text('Jour férié · Noël'), findsOneWidget);
      expect(find.byType(ClassSessionChip), findsNothing);
      expect(find.text('Reprise'), findsWidgets);
    });

    testWidgets('un conflit publié se voit aussi en consultation (ET27)', (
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
      expect(find.text('à résoudre avant de publier'), findsOneWidget);
      final chips = tester.widgetList<ClassSessionChip>(
        find.byType(ClassSessionChip),
      );
      expect([for (final c in chips) ?c.alert], ['Conflit avec 8e CTEB A']);
    });

    testWidgets('« maintenant » : la séance en cours, à l’heure de l’école', (
      tester,
    ) async {
      final base = sampleState(published7a());
      final cubit = timetableCubit(
        ClassTimetableState(
          status: ClassTimetableStatus.ready,
          options: base.options,
          cycles: base.cycles,
          classroomId: '7a',
          view: base.view,
          resumption: sampleResumption,
          currentWeek: sampleWeek(sampleResumption),
          calendar: sampleWeek(sampleResumption),
        ),
      );
      when(() => cubit.thisWeek).thenReturn(sampleResumption);
      await CaptureBench.pump(
        tester,
        // Mercredi 13 janvier 2027, 08:45 à Kinshasa.
        timetableScreen(cubit, now: DateTime.utc(2027, 1, 13, 7, 45)),
        size: const Size(1280, 1800),
      );
      await tester.pumpAndSettle();
      final current = tester
          .widgetList<ClassSessionChip>(find.byType(ClassSessionChip))
          .where((c) => c.now != null);
      expect(current.single.cell.subjectLabel, 'Français');
      expect(find.textContaining('Aujourd'), findsWidgets);
    });

    testWidgets('toucher une séance ouvre sa fiche, et une autre séance du '
        'cours sans la fermer', (tester) async {
      await open(
        tester,
        sampleState(published7a(bookings: bookingsOf(cells7b()))),
      );
      await tester.tap(find.text('Français').first);
      await tester.pumpAndSettle();
      Finder inside(String text) => find.descendant(
        of: find.byType(SessionPopin),
        matching: find.text(text),
      );
      expect(inside('5 / 5 h'), findsOneWidget);
      expect(inside('Salle 12'), findsOneWidget);
      expect(inside('ILUNGA ENSEIGNE AUSSI EN'), findsOneWidget);
      await tester.tap(inside('Ven. 07:30'));
      await tester.pumpAndSettle();
      expect(inside('07:30 – 08:20'), findsOneWidget);
    });

    testWidgets('un domaine filtré estompe les autres, puis s’efface', (
      tester,
    ) async {
      await open(tester, sampleState(published7a()));
      Iterable<SessionEmphasis> emphasis() => tester
          .widgetList<ClassSessionChip>(find.byType(ClassSessionChip))
          .map((c) => c.emphasis);
      await tester.tap(find.text('Langues'));
      await tester.pumpAndSettle();
      expect(emphasis(), contains(SessionEmphasis.dimmed));
      await tester.tap(find.text('Tous les domaines'));
      await tester.pumpAndSettle();
      expect(emphasis().toSet(), {SessionEmphasis.normal});
    });

    testWidgets('au doigt, toucher la carte d’un cours le repère', (
      tester,
    ) async {
      await open(tester, sampleState(published7a()));
      await tester.tap(find.text('4/4 h'));
      await tester.pumpAndSettle();
      final linked = tester
          .widgetList<ClassSessionChip>(find.byType(ClassSessionChip))
          .where((c) => c.emphasis == SessionEmphasis.linked);
      expect({for (final c in linked) c.cell.subjectLabel}, {'Sciences'});
    });
  });

  testWidgets('à la souris, cliquer la carte survolée la garde repérée', (
    tester,
  ) async {
    Set<String> linked() => {
      for (final c in tester.widgetList<ClassSessionChip>(
        find.byType(ClassSessionChip),
      ))
        if (c.emphasis == SessionEmphasis.linked) c.cell.subjectLabel,
    };
    await open(tester, sampleState(published7a()));
    final card = tester.getCenter(find.text('4/4 h'));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(card);
    await tester.pumpAndSettle();
    expect(linked(), {'Sciences'});
    await mouse.down(card);
    await mouse.up();
    await tester.pumpAndSettle();
    expect(linked(), {'Sciences'});
    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();
    expect(linked(), isEmpty);
  });

  testWidgets('survoler un enseignant repère tous ses cours', (tester) async {
    await open(tester, sampleState(published7a()));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(
      tester.getCenter(find.text('M. Kalala Tshimanga').first),
    );
    await tester.pumpAndSettle();
    final linked = tester
        .widgetList<ClassSessionChip>(find.byType(ClassSessionChip))
        .where((c) => c.emphasis == SessionEmphasis.linked);
    expect(
      {for (final c in linked) c.cell.subjectLabel},
      {'Technologie', 'Informatique'},
    );
  });

  testWidgets('au doigt, l’appui long sur une carte repère son enseignant', (
    tester,
  ) async {
    Set<String> linked() => {
      for (final c in tester.widgetList<ClassSessionChip>(
        find.byType(ClassSessionChip),
      ))
        if (c.emphasis == SessionEmphasis.linked) c.cell.subjectLabel,
    };
    await open(tester, sampleState(published7a()));
    final card = find.text('M. Kalala Tshimanga').first;
    await tester.longPress(card);
    await tester.pumpAndSettle();
    expect(linked(), {'Technologie', 'Informatique'});
    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(linked(), isEmpty);
  });

  group('états', () {
    testWidgets('aucun créneau : ETEELO les règle, aucun bouton', (
      tester,
    ) async {
      await open(tester, sampleState(empty7c(slots: false)));
      expect(find.text('Aucun créneau défini'), findsOneWidget);
      expect(find.text("Créer l'emploi du temps"), findsNothing);
    });

    testWidgets('aucun cours au programme', (tester) async {
      await open(tester, sampleState(empty7c(programme: false)));
      expect(find.text('Aucun cours au programme'), findsOneWidget);
      expect(find.text('Ouvrir le programme'), findsOneWidget);
    });

    testWidgets('pas encore d’emploi du temps : créer ou copier', (
      tester,
    ) async {
      final cubit = await open(tester, sampleState(empty7c()));
      expect(
        find.text('11 cours au programme · 30 h par semaine à placer.'),
        findsOneWidget,
      );
      expect(find.text("Copier d'une autre classe"), findsOneWidget);
      await tester.tap(find.text("Créer l'emploi du temps"));
      await tester.pump();
      verify(cubit.startDraft).called(1);
    });

    testWidgets('la classe se lit : le squelette, sans tuiles', (tester) async {
      final cubit = timetableCubit(sampleState(null, classroomId: '7a'));
      await CaptureBench.pump(tester, timetableScreen(cubit));
      expect(find.byType(TimetableSkeleton), findsOneWidget);
      expect(find.byType(AgendaRing), findsNothing);
    });

    testWidgets('hors ligne : la version de l’appareil, impression éteinte', (
      tester,
    ) async {
      await open(tester, sampleState(published7a()), online: false);
      expect(find.textContaining('Hors ligne.'), findsOneWidget);
      expect(
        tester
            .widget<TextButton>(
              find.widgetWithText(TextButton, 'Imprimer').last,
            )
            .onPressed,
        isNull,
      );
    });
  });

  group('brouillon', () {
    testWidgets('« Annuler » attend un geste à défaire', (tester) async {
      TextButton button() => tester.widget<TextButton>(
        find.widgetWithText(TextButton, 'Annuler').last,
      );
      await open(tester, sampleState(draft8b()));
      expect(button().onPressed, isNull);
      final cubit = await open(tester, sampleState(draft8b(), undoDepth: 1));
      button().onPressed!();
      await tester.pumpAndSettle();
      verify(cubit.undo).called(1);
      expect(find.text('Dernière modification annulée'), findsOneWidget);
    });

    testWidgets('un créneau : un cours en conflit est bloqué, les autres se '
        'posent', (tester) async {
      final cubit = await open(tester, sampleState(draft8b()));
      // Le premier « + » : mardi 07:30, où Kalala est en 7e CTEB A.
      await tester.tap(find.byIcon(Icons.add).first);
      await tester.pumpAndSettle();
      expect(find.text('Créneau 07:30 – 08:20'), findsOneWidget);
      expect(find.text('Kalala a déjà cours en 7e CTEB A'), findsNWidgets(2));
      await tester.tap(find.text('Technologie').last, warnIfMissed: false);
      await tester.pumpAndSettle();
      verifyNever(() => cubit.setCells(any()));
      await tester.tap(
        find
            .descendant(
              of: find.byType(SlotPopin),
              matching: find.text('reste 1 h'),
            )
            .first,
      );
      await tester.pumpAndSettle();
      final changes =
          verify(() => cubit.setCells(captureAny())).captured.single
              as List<CellChange>;
      expect(changes.single.day, Weekday.tue);
      expect(changes.single.course?.branchLabel, 'Anglais');
    });

    testWidgets('publier : l’avertissement ne retient pas, puis le communiqué '
        'est proposé, jamais envoyé', (tester) async {
      final cubit = timetableCubit(sampleState(draft8b()));
      final states = StreamController<ClassTimetableState>.broadcast();
      addTearDown(states.close);
      whenListen(cubit, states.stream, initialState: cubit.state);
      // Publié, le brouillon devient la version publiée.
      when(cubit.publish).thenAnswer((_) async {
        states.add(
          sampleState(
            redraft(
              draft8b(),
              draftId: null,
              draft: const [],
              publishedVersion: 1,
            ),
          ),
        );
        return const Right(unit);
      });
      await CaptureBench.pump(
        tester,
        BlocBuilder<ClassTimetableCubit, ClassTimetableState>(
          bloc: cubit,
          builder: (context, _) => timetableScreen(cubit),
        ),
        size: const Size(1280, 1800),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Publier').last);
      await tester.pumpAndSettle();
      expect(find.text('10 cours aux volumes non conformes'), findsOneWidget);
      expect(find.textContaining('notifié'), findsNothing);
      await tester.tap(find.text('Publier').last);
      await tester.pumpAndSettle(const Duration(milliseconds: 200));
      verify(cubit.publish).called(1);
      expect(find.byType(PublishedNotice), findsOneWidget);
      expect(find.textContaining('notifié'), findsNothing);
    });

    testWidgets('hors ligne, la publication dit pourquoi elle attend', (
      tester,
    ) async {
      final cubit = await open(tester, sampleState(draft8b()), online: false);
      await tester.tap(find.text('Publier').last);
      await tester.pumpAndSettle();
      expect(
        find.text('Hors ligne : la publication attend le retour du réseau.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Publier').last, warnIfMissed: false);
      await tester.pumpAndSettle();
      verifyNever(cubit.publish);
    });

    testWidgets('sans les autres classes, rien ne se pose', (tester) async {
      final cubit = await open(
        tester,
        sampleState(draft8b(othersKnown: false)),
      );
      expect(
        find.textContaining('Contrôle des conflits indisponible'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.add), findsNothing);
      await tester.tap(find.text('Français').last, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.byType(SlotPopin), findsNothing);
      verifyNever(() => cubit.setCells(any()));
    });
  });

  group('choix de la classe', () {
    testWidgets('fenêtre basse : une ligne et « Changer »', (tester) async {
      await open(
        tester,
        sampleState(published7a()),
        size: const Size(740, 360),
      );
      expect(find.text('7e CTEB A · Secondaire › 7e CTEB'), findsOneWidget);
      await tester.ensureVisible(find.text('Changer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Changer'));
      await tester.pumpAndSettle();
      expect(find.text('7e CTEB B'), findsOneWidget);
    });

    testWidgets('changer de classe et de vue passe par le cubit', (
      tester,
    ) async {
      final cubit = await open(tester, sampleState(published7a()));
      await tester.tap(find.text('7e CTEB B'));
      verify(() => cubit.selectClass('7b')).called(1);
      await tester.tap(find.text('Jour').last);
      verify(() => cubit.setMode(ClassTimetableMode.day)).called(1);
    });
  });
}
