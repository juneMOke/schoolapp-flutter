import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/communication/domain/entities/announcement_audience.dart';
import 'package:school_app_flutter/features/communication/presentation/bloc/pending_announcement_seed.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_records.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_scope.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_scope_options.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_cubit.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_state.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_rights.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/pages/calendar_family_notice.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/pages/school_calendar_page_actions.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/pages/school_calendar_replace_actions.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/calendar/calendar_detail_view.dart';

import '../../../helpers/capture_bench.dart';
import 'calendar_2026_fixture.dart';
import 'calendar_year_host.dart';

/// Prévenir les familles : proposé, jamais automatique (arbitrage 8).
void main() {
  const action = 'Prévenir les familles';
  late PendingAnnouncementSeed seed;

  setUp(() {
    seed = PendingAnnouncementSeed(owner: () => 'u');
    GetIt.instance.registerSingleton<PendingAnnouncementSeed>(seed);
  });
  tearDown(() => GetIt.instance.reset());

  late SchoolCalendarCubit cubit;

  Future<void> show(
    WidgetTester tester, {
    Calendar2026Repository? repository,
    CalendarRights rights = kDirector,
    bool published = true,
    CalendarView view = CalendarView.list,
  }) async {
    cubit = await openYear(
      repository ?? Calendar2026Repository(published: published),
    );
    cubit.setView(view);
    addTearDown(cubit.close);
    await CaptureBench.pump(
      tester,
      YearHost(cubit: cubit, rights: rights),
      size: const Size(1440, 1600),
    );
    await tester.pumpAndSettle();
  }

  Future<void> delete(WidgetTester tester, String title) async {
    await tester.tap(find.text(title));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer').last);
    await tester.pumpAndSettle();
    expect(find.text('Événement supprimé'), findsOneWidget);
  }

  Future<void> edit(WidgetTester tester, String title) async {
    await tester.tap(find.text(title));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Modifier'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '$title (bis)');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(EteeloButton, 'Enregistrer'));
    await tester.pumpAndSettle();
  }

  testWidgets('en vigueur, supprimé : communiqué prérempli, à toute l’école', (
    tester,
  ) async {
    await show(tester);
    await delete(tester, 'Assemblée générale');
    expect(seed.take(), isNull);
    await tester.tap(find.text(action));
    await tester.pumpAndSettle();
    final content = seed.take()!;
    expect(content.title, 'Assemblée générale');
    expect(content.body, contains('samedi 17 oct. 2026'));
    expect(content.body, contains("n'est plus au calendrier"));
    expect(content.audience, const SchoolAudience());
  });

  testWidgets('en vigueur, modifié : proposé', (tester) async {
    await show(tester);
    await edit(tester, 'Assemblée générale');
    await tester.tap(find.text(action));
    await tester.pumpAndSettle();
    expect(seed.take()!.title, 'Assemblée générale (bis)');
  });

  testWidgets('interrogations : rien', (tester) async {
    await show(tester);
    await delete(tester, 'Interrogations P1');
    expect(find.text(action), findsNothing);
  });

  testWidgets('sans le droit d’envoyer un communiqué : rien', (tester) async {
    await show(tester, rights: kSecretary);
    await delete(tester, 'Assemblée générale');
    expect(find.text(action), findsNothing);
  });

  testWidgets('brouillon : rien', (tester) async {
    await show(tester, published: false);
    await delete(tester, 'Assemblée générale');
    expect(find.text(action), findsNothing);
  });

  testWidgets('publication : proposée, avec les bornes de l’année', (
    tester,
  ) async {
    await show(tester, published: false);
    await tester.tap(find.widgetWithText(EteeloButton, 'Publier'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Publier').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(action));
    await tester.pumpAndSettle();
    final content = seed.take()!;
    expect(content.title, 'Calendrier scolaire 2026-2027');
    expect(content.body, contains('lundi 7 sept. 2026'));
    expect(content.body, contains('vendredi 9 juil. 2027'));
  });

  testWidgets('la note seule a changé : rien (M3)', (tester) async {
    await show(tester);
    await tester.tap(find.text('Assemblée générale'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Modifier'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Salle 2');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(EteeloButton, 'Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('Événement modifié'), findsOneWidget);
    expect(find.text(action), findsNothing);
  });

  testWidgets('en attente d’envoi : proposé quand le serveur l’a pris (M3)', (
    tester,
  ) async {
    final repository = Calendar2026Repository()
      ..written = RecordSyncState.pending;
    await show(tester, repository: repository);
    await edit(tester, 'Assemblée générale');
    expect(find.text('Événement modifié'), findsOneWidget);
    expect(find.text(action), findsNothing);
    repository.written = RecordSyncState.synced;
    await repository.saveEvent(
      calendarId: 'cal-2026-2027',
      element: repository.saved.last,
    );
    repository.signal.add(null);
    await tester.pumpAndSettle();
    expect(find.text(action), findsOneWidget);
  });

  testWidgets('refusé, ou jamais parti : rien (M3)', (tester) async {
    for (final state in [RecordSyncState.failed, RecordSyncState.pending]) {
      await show(tester, repository: Calendar2026Repository()..written = state);
      await edit(tester, 'Assemblée générale');
      await tester.pump(AppSnackBar.sendingDuration);
      await tester.pumpAndSettle();
      expect(find.text(action), findsNothing);
      await tester.pump(AppSnackBar.offerDuration);
      await tester.pumpAndSettle();
    }
  });

  testWidgets('suppression en attente : rien avant l’envoi (M3)', (
    tester,
  ) async {
    final repository = Calendar2026Repository()
      ..written = RecordSyncState.pending;
    await show(tester, repository: repository);
    await delete(tester, 'Assemblée générale');
    expect(find.text(action), findsNothing);
    repository.pending = 0;
    repository.signal.add(null);
    await tester.pumpAndSettle();
    expect(find.text(action), findsOneWidget);
  });

  testWidgets('la proposition se retire seule (M2)', (tester) async {
    await show(tester);
    await delete(tester, 'Assemblée générale');
    expect(find.text(action), findsOneWidget);
    await tester.pump(AppSnackBar.offerDuration);
    await tester.pumpAndSettle();
    expect(find.text(action), findsNothing);
  });

  testWidgets('la proposition se ferme en quittant l’écran (M2)', (
    tester,
  ) async {
    final shown = ValueNotifier(true);
    addTearDown(shown.dispose);
    cubit = await openYear(Calendar2026Repository());
    cubit.setView(CalendarView.list);
    addTearDown(cubit.close);
    await CaptureBench.pump(
      tester,
      ValueListenableBuilder(
        valueListenable: shown,
        builder: (_, here, _) => here
            ? YearHost(cubit: cubit)
            : const Scaffold(body: Text('Autre page')),
      ),
      size: const Size(1440, 1600),
    );
    await tester.pumpAndSettle();
    await delete(tester, 'Assemblée générale');
    expect(find.text(action), findsOneWidget);
    shown.value = false;
    await tester.pumpAndSettle();
    expect(find.text('Autre page'), findsOneWidget);
    expect(find.text(action), findsNothing);
  });

  testWidgets('une période rétablie avec ses sous-périodes : toutes citées '
      '(M3)', (tester) async {
    final periods = [
      for (final e in kNational)
        if (e.nature == CalendarNature.period && e.periodOrder == 1) e,
    ];
    expect(periods.length, greaterThan(1));
    final replacements = [
      for (final e in periods)
        CalendarElement(
          id: 'r-${e.id}',
          source: CalendarSource.school,
          nature: e.nature,
          title: e.title,
          startDate: e.startDate,
          endDate: e.endDate.subtract(const Duration(days: 1)),
          rhythm: e.rhythm,
          periodOrder: e.periodOrder,
          subPeriodOrder: e.subPeriodOrder,
          replaces: e.id,
        ),
    ];
    await show(
      tester,
      repository: Calendar2026Repository(
        events: [
          for (final e in replacements)
            SchoolEventRecord(
              element: e,
              calendarId: 'cal-2026-2027',
              clientUpdatedAtMs: 1,
              knownToServer: true,
            ),
        ],
      ),
    );
    final actions = SchoolCalendarPageActions(
      tester.element(find.byType(CalendarDetailView)),
      cubit,
      kDirector,
    );
    unawaited(actions.restore(replacements.first));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rétablir la date nationale'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(action));
    await tester.pumpAndSettle();
    final content = seed.take()!;
    expect(content.title, 'Calendrier scolaire 2026-2027');
    expect(content.body.split('\n'), hasLength(periods.length));
  });

  testWidgets('la portée change : l’ancienne et la nouvelle (M3)', (
    tester,
  ) async {
    await show(tester);
    const scopes = CalendarScopeOptions(
      levels: [
        CalendarLevelOption(cycleCode: 'A', code: '1', name: '1', id: 'a1'),
        CalendarLevelOption(cycleCode: 'A', code: '2', name: '2', id: 'a2'),
        CalendarLevelOption(cycleCode: 'A', code: '3', name: '3', id: 'a3'),
      ],
    );
    CalendarElement at(String level) => schoolEvents().first.element.copyWith(
      scope: LevelScope(cycleCode: 'A', levelCode: level),
    );
    final content = CalendarFamilyNotice.events(
      tester.element(find.byType(YearHost)),
      [at('2')],
      scopes,
      yearLabel: '2026-2027',
      before: at('1'),
    );
    expect((content.audience as LevelsAudience).levelIds, ['a1', 'a2']);
  });

  test('un cycle ou un niveau vise ses niveaux ; l’inconnu, personne', () {
    const scopes = CalendarScopeOptions(
      cycles: [
        CalendarCycleOption(
          code: 'PRI',
          name: 'Primaire',
          rhythm: PeriodRhythm.trimester,
        ),
        CalendarCycleOption(
          code: 'SEC',
          name: 'Secondaire',
          rhythm: PeriodRhythm.semester,
        ),
      ],
      levels: [
        CalendarLevelOption(cycleCode: 'PRI', code: '1', name: '1re', id: 'p1'),
        CalendarLevelOption(cycleCode: 'PRI', code: '2', name: '2e', id: 'p2'),
        CalendarLevelOption(cycleCode: 'SEC', code: '1', name: '1re', id: 's1'),
      ],
    );
    List<String> ids(CalendarScope scope) =>
        (CalendarFamilyNotice.audience([scope], scopes) as LevelsAudience)
            .levelIds;
    expect(ids(const CycleScope('PRI')), ['p1', 'p2']);
    expect(ids(const LevelScope(cycleCode: 'SEC', levelCode: '1')), ['s1']);
    expect(ids(const RhythmScope(PeriodRhythm.trimester)), ['p1', 'p2']);
    expect(ids(const UnknownScope('?')), isEmpty);
  });
}
