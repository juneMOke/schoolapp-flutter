import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/communication/domain/entities/announcement_audience.dart';
import 'package:school_app_flutter/features/communication/presentation/bloc/pending_announcement_seed.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_scope.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_scope_options.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_state.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_rights.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/pages/calendar_announcement.dart';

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

  Future<void> show(
    WidgetTester tester, {
    CalendarRights rights = kDirector,
    bool published = true,
    CalendarView view = CalendarView.list,
  }) async {
    final cubit = await openYear(Calendar2026Repository(published: published));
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
        (CalendarAnnouncement.audience(scope, scopes) as LevelsAudience)
            .levelIds;
    expect(ids(const CycleScope('PRI')), ['p1', 'p2']);
    expect(ids(const LevelScope(cycleCode: 'SEC', levelCode: '1')), ['s1']);
    expect(ids(const RhythmScope(PeriodRhythm.trimester)), ['p1', 'p2']);
    expect(ids(const UnknownScope('?')), isEmpty);
  });
}
