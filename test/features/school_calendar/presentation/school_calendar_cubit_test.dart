import 'package:dartz/dartz.dart' hide State;
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_records.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_refusal.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/school_calendar.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_cubit.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_state.dart';

import 'calendars_demo.dart';
import 'fake_calendar_repository.dart';

class _Unreachable extends FakeCalendarRepository {
  final ids = <String?>[];
  Failure failure = const NetworkFailure();
  int _next = 0;

  @override
  String newEventId() => 'id-${_next++}';

  @override
  Future<Either<Failure, SchoolCalendar>> create(
    String yearLabel, {
    String? id,
  }) async {
    ids.add(id);
    return Left(failure);
  }
}

Future<void> _restore(
  SchoolCalendarCubit cubit, {
  required String year,
  DateTime? month,
}) => cubit.restore(
  year: year,
  view: CalendarView.month,
  month: month,
  day: null,
  hidden: const {},
  source: CalendarSourceFilter.all,
  verifyOnly: false,
  rhythm: null,
);

void main() {
  late FakeCalendarRepository repository;
  late SchoolCalendarCubit cubit;

  late DateTime now;
  setUp(() async {
    now = DateTime(2026, 6, 10, 23, 30);
    repository = FakeCalendarRepository();
    cubit = SchoolCalendarCubit(repository, schoolToday: () => now);
    await cubit.load();
  });
  tearDown(() => cubit.close());

  test('la liste trouve le calendrier en vigueur', () {
    expect(cubit.state.status, SchoolCalendarStatus.ready);
    expect(cubit.state.inForce!.yearLabel, '2025-2026');
    expect(
      cubit.state.phaseOf(cubit.state.library.calendars[1]),
      CalendarPhase.draft,
    );
  });

  test(
    'ouvrir un calendrier : mois en cours, cadre + événements, rythme majoritaire',
    () async {
      await cubit.open('2025-2026');
      final state = cubit.state;
      expect(state.month, d(2026, 6, 1));
      expect(state.rhythmFor(state.openYear), PeriodRhythm.semester);
      expect(state.allElements.map((e) => e.id), ['p-s', 'ferie', 'reunion']);
      cubit.setRhythm(PeriodRhythm.trimester);
      expect(cubit.state.allElements.map((e) => e.id), [
        'p-t',
        'ferie',
        'reunion',
      ]);
    },
  );

  test('un brouillon s’ouvre à son premier mois', () async {
    await cubit.open('2026-2027');
    expect(cubit.state.month, d(2026, 9, 1));
  });

  test('légende, source et « à vérifier » filtrent', () async {
    await cubit.open('2025-2026');
    cubit.toggleNature(CalendarNature.publicHoliday);
    expect(cubit.state.visibleElements.map((e) => e.id), ['p-s', 'reunion']);
    cubit.toggleNature(CalendarNature.publicHoliday);
    cubit.setSource(CalendarSourceFilter.school);
    expect(cubit.state.visibleElements.map((e) => e.id), ['reunion']);
    cubit.setSource(CalendarSourceFilter.all);
    cubit.setVerifyOnly(true);
    expect(cubit.state.view, CalendarView.list);
    expect(cubit.state.visibleElements.map((e) => e.id), ['reunion']);
    expect(cubit.state.toVerifyCount, 1);
  });

  test('le mois ne sort pas de l’année', () async {
    await cubit.open('2025-2026');
    cubit.shiftMonth(1);
    expect(cubit.state.month, d(2026, 7, 1));
    cubit.shiftMonth(1);
    expect(cubit.state.month, d(2026, 7, 1));
  });

  test('toucher un jour le sélectionne, le retoucher le libère', () async {
    await cubit.open('2025-2026');
    cubit.selectDay(d(2026, 6, 9));
    expect(cubit.state.selectedDay, d(2026, 6, 9));
    cubit.selectDay(d(2026, 6, 9));
    expect(cubit.state.selectedDay, isNull);
  });

  test('« date vérifiée » enregistre l’élément sans la marque', () async {
    await cubit.open('2025-2026');
    await cubit.verify(cubit.state.events.single.element);
    expect(repository.saved.single.toVerify, isFalse);
  });

  test('un rythme absent du cadre ne vide pas l’année', () async {
    // Le cadre 2025-2026 porte les deux rythmes, un cadre à semestres un seul.
    expect(cubit.state.rhythmsOf('2025-2026'), hasLength(2));
    repository.nationalRhythms = {PeriodRhythm.trimester};
    await cubit.load();
    expect(cubit.state.rhythmsOf('2025-2026'), [PeriodRhythm.trimester]);
    expect(cubit.state.rhythmFor('2025-2026'), PeriodRhythm.trimester);
    // Sans cadre : les rythmes de l'école.
    expect(cubit.state.rhythmsOf('2026-2027'), hasLength(2));
  });

  group('l’écran suit ce qui se passe derrière lui', () {
    Future<void> settle() => Future<void>.delayed(Duration.zero);

    test('la fin d’un envoi débloque « Publier »', () async {
      repository.pending = 1;
      await cubit.open('2025-2026');
      expect(cubit.state.pendingCount, 1);
      repository
        ..pending = 0
        ..signal.add(null);
      await settle();
      expect(cubit.state.pendingCount, 0);
    });

    test('le lendemain, une relecture compte depuis le nouveau jour', () async {
      await cubit.open('2025-2026');
      now = DateTime(2026, 6, 11, 0, 5);
      await cubit.load();
      expect(cubit.state.today, d(2026, 6, 11));
    });

    test('après fermeture, un signal n’émet rien', () async {
      await cubit.close();
      repository.signal.add(null);
      await settle();
      expect(repository.signal.hasListener, isFalse);
    });

    test('vérifier le dernier élément éteint le filtre', () async {
      await cubit.open('2025-2026', verifyOnly: true);
      expect(cubit.state.verifyOnly, isTrue);
      repository
        ..stored = [
          for (final r in repository.stored)
            SchoolEventRecord(
              element: r.element.copyWith(toVerify: false),
              calendarId: r.calendarId,
              clientUpdatedAtMs: 2,
            ),
        ]
        ..signal.add(null);
      await settle();
      expect(cubit.state.verifyOnly, isFalse);
      expect(cubit.state.visibleElements, isNotEmpty);
    });

    test('« à vérifier » rallume tout, et s’oublie en fermant', () async {
      await cubit.open('2025-2026');
      cubit
        ..toggleNature(CalendarNature.schoolLife)
        ..setSource(CalendarSourceFilter.national)
        ..setVerifyOnly(true);
      expect(cubit.state.visibleElements.map((e) => e.id), ['reunion']);
      cubit.closeCalendar();
      expect(cubit.state.verifyOnly, isFalse);
    });

    test('une adresse hors de l’année revient au mois par défaut', () async {
      await cubit.open('2025-2026');
      final usual = cubit.state.month;
      await _restore(cubit, year: '2025-2026', month: d(2031, 1, 1));
      expect(cubit.state.month, usual);
    });

    test('une année inconnue ramène à la liste', () async {
      await _restore(cubit, year: '2099-2100');
      await cubit.load();
      expect(cubit.state.openYear, isNull);
    });

    test('une saisie va dans le calendrier où elle a commencé', () async {
      await cubit.open('2025-2026');
      final started = cubit.state.calendar!.id;
      final element = cubit.state.events.single.element;
      cubit.closeCalendar();
      final result = await cubit.saveEvent(element, calendarId: started);
      expect(result.isRight(), isTrue);
      expect(repository.savedIn, [started]);
    });
  });

  test('un nouvel essai garde l’identifiant du premier', () async {
    final repo = _Unreachable();
    final c = SchoolCalendarCubit(repo, schoolToday: () => d(2026, 6, 10));
    addTearDown(c.close);
    await c.load();
    await c.create('2027-2028');
    await c.create('2027-2028');
    await c.create('2028-2029');
    repo.failure = const CalendarRefusalFailure(CalendarRefusal.yearTaken);
    await c.create('2027-2028');
    await c.create('2027-2028');
    // La réponse perdue se retente à l'identique ; un refus clôt l'essai.
    expect(repo.ids, ['id-0', 'id-0', 'id-1', 'id-0', 'id-2']);
  });

  test('créer ouvre le brouillon rendu', () async {
    final result = await cubit.create('2027-2028');
    expect(result.isRight(), isTrue);
    expect(cubit.state.openYear, '2027-2028');
  });

  test(
    'la liste compte chaque calendrier sans l’ouvrir, au rythme effectif',
    () {
      final state = cubit.state;
      final current = state.summaryOf(state.inForce!);
      // Le cadre porte un jeu de périodes par rythme : un seul est compté.
      expect(current.nationalCount, 2);
      expect(current.schoolCount, 1);
      expect(current.toVerifyCount, 1);
      expect(current.countOf(CalendarNature.schoolLife), 1);
      final draft = state.summaryOf(state.library.calendars[1]);
      expect(draft.elements, isEmpty);
    },
  );

  test('fermer un calendrier garde les comptes de la liste', () async {
    await cubit.open('2025-2026');
    cubit.closeCalendar();
    expect(cubit.state.summaryOf(cubit.state.inForce!).schoolCount, 1);
  });

  group('la liste (v2)', () {
    test(
      'un tirage manqué se tait tant que l’appareil a un calendrier',
      () async {
        final c =
            await (DemoCalendars()..refreshFailure = const NetworkFailure())
                .cubit(pull: true);
        expect(c.state.status, SchoolCalendarStatus.ready);
        await c.close();
      },
    );

    test('sans calendrier, la raison du tirage manqué se dit', () async {
      final repo = DemoCalendars()
        ..calendars = []
        ..refreshFailure = const UnauthorizedFailure();
      final c = await repo.cubit(pull: true);
      expect(c.state.status, SchoolCalendarStatus.failure);
      expect(c.state.failure, isA<UnauthorizedFailure>());
      repo.refreshFailure = null;
      await c.retry();
      expect(c.state.status, SchoolCalendarStatus.ready);
      await c.close();
    });

    test('un autre calendrier s’ouvre sans les filtres du précédent', () async {
      final c = await DemoCalendars().cubit();
      await c.open('2027-2028', verifyOnly: true);
      expect(c.state.verifyOnly, isTrue);
      expect(c.state.view, CalendarView.list);
      expect(c.state.visibleElements, hasLength(7));
      await c.open('2026-2027');
      expect(c.state.verifyOnly, isFalse);
      expect(c.state.view, CalendarView.month);
      await c.close();
    });
  });
}
