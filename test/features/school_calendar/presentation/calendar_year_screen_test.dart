import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/overlays/publish_calendar_dialog.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/month/calendar_month_day_cell.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/calendar/calendar_legend_parts.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_records.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_refusal.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_scope_options.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_cubit.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_state.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_rights.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_hero_tiles.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/calendar/calendar_day_agenda.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/calendar/calendar_toolbar.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/month/school_calendar_month_grid.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/overlays/element_detail_sheet.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/overlays/event_form_dialog.dart';

import '../../../helpers/capture_bench.dart';
import '../../../test_helpers/reference_formats.dart';
import 'calendar_2026_fixture.dart';
import 'calendar_year_host.dart';
import 'fake_calendar_repository.dart';

void main() {
  Future<SchoolCalendarCubit> show(
    WidgetTester tester, {
    Calendar2026Repository? repository,
    CalendarRights rights = kDirector,
    Size size = const Size(1440, 1600),
    double textScale = 1,
    bool online = true,
    CalendarView view = CalendarView.month,
    DateTime? today,
  }) async {
    final cubit = await openYear(
      repository ?? Calendar2026Repository(),
      today: today,
    );
    cubit.setView(view);
    addTearDown(cubit.close);
    await CaptureBench.pump(
      tester,
      YearHost(cubit: cubit, rights: rights, online: online),
      size: size,
      textScale: textScale,
      still: true,
    );
    await tester.pumpAndSettle();
    return cubit;
  }

  AgendaHeroTile tile(WidgetTester tester, String label) => tester
      .widgetList<AgendaHeroTile>(find.byType(AgendaHeroTile))
      .firstWhere((t) => t.label == label);

  Finder button(String label) => find.widgetWithText(EteeloButton, label);

  group('bandeau (AN1, AN3)', () {
    testWidgets('semaine, examen en cours, 21 imposés et 10 internes', (
      tester,
    ) async {
      final cubit = await show(tester);
      expect(find.text('Semaine 16 / 44'), findsOneWidget);
      expect(find.text('36 %'), findsOneWidget);
      expect(tile(tester, 'Période').text, 'Examens du 1er semestre');
      expect(tile(tester, 'Prochaine échéance').text, 'J−4');
      expect(tile(tester, 'Cadre national').count, 21);
      expect(tile(tester, 'Internes').count, 10);

      await tester.tap(find.text('INTERNES'));
      await tester.pumpAndSettle();
      expect(cubit.state.source, CalendarSourceFilter.school);
      await tester.tap(find.text('INTERNES'));
      await tester.pumpAndSettle();
      expect(cubit.state.source, CalendarSourceFilter.all);
    });

    testWidgets('brouillon repris : la tuile « À vérifier » filtre (AN13)', (
      tester,
    ) async {
      final cubit = await show(
        tester,
        repository: Calendar2026Repository(
          published: false,
          events: schoolEvents(verify: true),
        ),
      );
      expect(tile(tester, 'À vérifier').count, 7);
      await tester.tap(find.text('À VÉRIFIER'));
      await tester.pumpAndSettle();
      expect(cubit.state.verifyOnly, isTrue);
      expect(cubit.state.view, CalendarView.list);
      expect(find.text('Tout afficher'), findsOneWidget);
    });
  });

  testWidgets('deux rythmes : le choix paraît, et tout suit (AN23)', (
    tester,
  ) async {
    await show(tester);
    expect(find.text('Trimestres'), findsNothing);
    final cubit = await show(
      tester,
      repository: Calendar2026Repository(twoRhythms: true),
    );
    // Le compteur de chaque puce, dans l'ordre de la légende.
    List<int> counts() => [
      for (final chip in tester.widgetList<CalendarLegendChip>(
        find.byType(CalendarLegendChip),
      ))
        chip.count,
    ];
    // Les éléments sans rythme, plus un de chaque par semestre, deux par
    // trimestre ; les interrogations et les fériés n'en ont pas.
    expect(counts(), [4, 4, 6, 4, 9, 7]);
    await tester.tap(find.text('Trimestres'));
    await tester.pumpAndSettle();
    expect(cubit.state.rhythmFor(cubit.state.openYear), PeriodRhythm.trimester);
    expect(counts(), [6, 4, 7, 5, 9, 8]);
  });

  testWidgets('toutes les natures éteintes : message, rien d’autre (AN2)', (
    tester,
  ) async {
    final cubit = await show(tester);
    CalendarNature.values.forEach(cubit.toggleNature);
    await tester.pumpAndSettle();
    expect(
      find.text('Réactivez des catégories dans la légende.'),
      findsOneWidget,
    );
    expect(find.byType(SchoolCalendarMonthGrid), findsNothing);
  });

  group('un jour de la grille (AN5)', () {
    Finder day(String label) => find.bySemanticsLabel(RegExp(label)).first;

    testWidgets('libre : la fenêtre d’ajout à cette date', (tester) async {
      await show(tester);
      await tester.tap(day('5 décembre 2026'));
      await tester.pumpAndSettle();
      final form = tester.widget<EventFormDialog>(find.byType(EventFormDialog));
      expect(form.initialDay, d(2026, 12, 5));
    });

    testWidgets('un élément : son détail', (tester) async {
      await show(tester);
      await tester.tap(day('30 décembre 2026'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.byType(ElementDetailSheet), findsOneWidget);
    });

    testWidgets('plusieurs : la colonne se limite à ce jour', (tester) async {
      final cubit = await show(tester);
      final cell = tester.getRect(day('25 décembre 2026'));
      await tester.tapAt(cell.topCenter + const Offset(0, 8));
      await tester.pumpAndSettle();
      expect(cubit.state.selectedDay, d(2026, 12, 25));
      expect(find.text('Tout le mois'), findsOneWidget);
    });

    testWidgets('sans droit d’ajouter : un jour libre ne fait rien', (
      tester,
    ) async {
      await show(tester, rights: kTeacher);
      await tester.tap(day('5 décembre 2026'));
      await tester.pumpAndSettle();
      expect(find.byType(EventFormDialog), findsNothing);
      expect(button('Ajouter'), findsNothing);
      expect(find.text('Ajouter un événement'), findsNothing);
    });
  });

  testWidgets('téléphone : l’agenda du jour, puis le jour suivant (AN8)', (
    tester,
  ) async {
    final cubit = await show(tester, size: const Size(360, 1600));
    expect(find.byType(CalendarDayAgenda), findsOneWidget);
    expect(find.text('Agenda'), findsOneWidget);
    expect(find.text("Dimanche 27 décembre · Aujourd'hui"), findsOneWidget);
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.byTooltip('Jour suivant'));
      await tester.pumpAndSettle();
    }
    // Le jour traverse le mois.
    expect(cubit.state.selectedDay, d(2027, 1, 1));
    expect(cubit.state.month, d(2027, 1, 1));
    expect(find.text('Vendredi 1 janvier'), findsOneWidget);
    expect(find.text('Nouvel An'), findsOneWidget);
    await tester.tap(find.textContaining('Ajouter le 1'));
    await tester.pumpAndSettle();
    expect(find.byType(EventFormDialog), findsOneWidget);
  });

  group('rôles et états (DR, AN16, AN18)', () {
    testWidgets('directeur, publié : ni Publier, ni avis', (tester) async {
      await show(tester);
      expect(button('Imprimer'), findsOneWidget);
      expect(button('Dupliquer'), findsOneWidget);
      expect(button('Ajouter'), findsOneWidget);
      expect(button('Publier'), findsNothing);
    });

    testWidgets('conseiller, brouillon : ajoute, ne publie pas', (
      tester,
    ) async {
      await show(
        tester,
        rights: kAdvisor,
        repository: Calendar2026Repository(published: false),
      );
      expect(button('Publier'), findsNothing);
      await tester.tap(button('Ajouter'));
      await tester.pumpAndSettle();
      final form = tester.widget<EventFormDialog>(find.byType(EventFormDialog));
      expect(form.natures, {CalendarNature.assessment, CalendarNature.exam});
    });

    testWidgets('secrétariat : la vie de l’école seule (DR1)', (tester) async {
      await show(tester, rights: kSecretary, view: CalendarView.list);
      await tester.tap(find.text('Interrogations P2'));
      await tester.pumpAndSettle();
      expect(find.byType(ElementDetailSheet), findsOneWidget);
      expect(find.text('Modifier'), findsNothing);
      expect(find.text('Supprimer'), findsNothing);
      await tester.tap(find.text('Fermer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Assemblée générale'));
      await tester.pumpAndSettle();
      expect(find.text('Modifier'), findsOneWidget);
      expect(find.text('Supprimer'), findsOneWidget);
    });

    testWidgets('archivé : consultation seule, l’impression reste (AN18)', (
      tester,
    ) async {
      await show(tester, today: d(2027, 10, 1), view: CalendarView.list);
      expect(
        find.text('Calendrier archivé : consultation seule.'),
        findsOneWidget,
      );
      expect(button('Ajouter'), findsNothing);
      expect(button('Publier'), findsNothing);
      expect(button('Imprimer'), findsOneWidget);
      await tester.tap(find.text('Assemblée générale'));
      await tester.pumpAndSettle();
      expect(find.byType(ElementDetailSheet), findsOneWidget);
      expect(find.text('Modifier'), findsNothing);
      expect(find.text('Supprimer'), findsNothing);
    });

    testWidgets('brouillon : Dupliquer absent, Imprimer présent', (
      tester,
    ) async {
      await show(tester, repository: Calendar2026Repository(published: false));
      expect(button('Dupliquer'), findsNothing);
      expect(button('Imprimer'), findsOneWidget);
      expect(
        tester.widget<EteeloButton>(button('Publier')).onPressed,
        isNotNull,
      );
    });

    testWidgets('hors ligne : Publier grisé, l’ajout reste', (tester) async {
      await show(
        tester,
        online: false,
        repository: Calendar2026Repository(published: false),
      );
      expect(tester.widget<EteeloButton>(button('Publier')).onPressed, isNull);
      expect(
        tester.widget<EteeloButton>(button('Ajouter')).onPressed,
        isNotNull,
      );
      expect(find.textContaining('Hors ligne.'), findsOneWidget);
    });
  });

  testWidgets('supprimer ne cite ni élèves ni parents', (tester) async {
    final repository = Calendar2026Repository();
    await show(tester, repository: repository, view: CalendarView.list);
    await tester.tap(find.text('Assemblée générale'));
    await tester.pumpAndSettle();
    expect(find.text('Mme Test (CP)'), findsOneWidget);
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();
    expect(find.textContaining('disparaît du calendrier'), findsOneWidget);
    expect(find.textContaining(RegExp('élève|parent')), findsNothing);
    await tester.tap(find.text('Supprimer').last);
    await tester.pumpAndSettle();
    expect(repository.deleted.single.title, 'Assemblée générale');
  });

  testWidgets('examen le seul jour de Noël : refusé, et dit pourquoi (AN11)', (
    tester,
  ) async {
    Future<void> form(DateTime start, DateTime end) async {
      await CaptureBench.pump(
        tester,
        Scaffold(
          body: EventFormDialog(
            newId: 'n',
            yearLabel: '2026-2027',
            natures: const {CalendarNature.exam},
            scopes: const CalendarScopeOptions(),
            yearStart: d(2026, 9, 7),
            yearEnd: d(2027, 7, 9),
            nationalElements: kNational,
            initial: event('Examen', CalendarNature.exam, start, end).element,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Examen oral');
      await tester.pumpAndSettle();
    }

    const refusal =
        'Un examen ne peut pas tomber uniquement sur un jour férié national.';
    await form(d(2026, 12, 25), d(2026, 12, 25));
    expect(find.text(refusal), findsOneWidget);
    expect(
      tester.widget<EteeloButton>(button('Enregistrer')).onPressed,
      isNull,
    );
    await tester.pumpWidget(const SizedBox());
    // À cheval sur le férié : un avertissement, sans blocage.
    await form(d(2026, 12, 24), d(2026, 12, 25));
    expect(find.text(refusal), findsNothing);
    expect(
      tester.widget<EteeloButton>(button('Enregistrer')).onPressed,
      isNotNull,
    );
  });

  group('publier', () {
    Finder confirm() => find.text('Publier').last;

    testWidgets('l’envoi qui finit débloque la fenêtre ouverte (AN14)', (
      tester,
    ) async {
      final repository = Calendar2026Repository(published: false)..pending = 1;
      await show(tester, repository: repository);
      await tester.tap(button('Publier'));
      await tester.pumpAndSettle();
      expect(find.textContaining('attendent d'), findsOneWidget);
      await tester.tap(confirm());
      await tester.pumpAndSettle();
      expect(repository.published_, 0);
      repository
        ..pending = 0
        ..signal.add(null);
      await tester.pumpAndSettle();
      expect(find.textContaining('attendent d'), findsNothing);
      await tester.tap(confirm());
      await tester.pumpAndSettle();
      expect(repository.published_, 1);
    });

    test('un remplacement orphelin ou un ajout refusé ne bloque pas', () async {
      final outside = d(2027, 8, 20);
      SchoolEventRecord sent(String id, {String? replaces, bool no = false}) {
        final base = event(id, CalendarNature.schoolLife, outside);
        return SchoolEventRecord(
          element: replaces == null
              ? base.element
              : base.element.withReplaces(replaces),
          calendarId: base.calendarId,
          clientUpdatedAtMs: 1,
          syncState: no ? RecordSyncState.failed : RecordSyncState.synced,
        );
      }

      final cubit = await openYear(
        Calendar2026Repository(
          published: false,
          events: [
            sent('Fête'),
            sent('Orphelin', replaces: 'parti-du-cadre'),
            sent('Refusé', no: true),
          ],
        ),
      );
      addTearDown(cubit.close);
      expect(
        cubit.state.outOfYearOf(cubit.state.calendar!).map((e) => e.title),
        ['Fête'],
      );
    });

    testWidgets('sans cadre : dit pourquoi, et bloque (AN14)', (tester) async {
      final repository = Calendar2026Repository(
        published: false,
        hasFramework: false,
      );
      await show(tester, repository: repository);
      await tester.tap(button('Publier'));
      await tester.pumpAndSettle();
      expect(find.textContaining("n'est pas encore publié"), findsOneWidget);
      await tester.tap(confirm(), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(repository.published_, 0);
    });

    testWidgets('événement hors du cadre : nommé avant l’envoi (AN22)', (
      tester,
    ) async {
      final repository = Calendar2026Repository(
        published: false,
        events: [
          ...schoolEvents(),
          event('Kermesse', CalendarNature.schoolLife, d(2027, 7, 12)),
        ],
      );
      await show(tester, repository: repository);
      await tester.tap(button('Publier'));
      await tester.pumpAndSettle();
      expect(find.textContaining('« Kermesse » ·'), findsOneWidget);
      await tester.tap(confirm(), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(repository.published_, 0);
    });

    testWidgets('refus du serveur : la fenêtre revient et nomme (AN22)', (
      tester,
    ) async {
      final repository = Calendar2026Repository(published: false)
        ..publishResults.add(
          const Left(
            CalendarRefusalFailure(
              CalendarRefusal.eventsOutOfYear,
              eventIds: ['Proclamation finale'],
            ),
          ),
        );
      await show(tester, repository: repository);
      await tester.tap(button('Publier'));
      await tester.pumpAndSettle();
      await tester.tap(confirm());
      await tester.pumpAndSettle();
      expect(find.textContaining('« Proclamation finale » ·'), findsOneWidget);
      expect(repository.published_, 0);
      expect(repository.refreshes, 1);
    });

    testWidgets('examen sur un férié seul : nommé avant l’envoi', (
      tester,
    ) async {
      final repository = Calendar2026Repository(
        published: false,
        events: [
          ...schoolEvents(),
          event('Oral de Noël', CalendarNature.exam, d(2026, 12, 25)),
        ],
      );
      await show(tester, repository: repository);
      await tester.tap(button('Publier'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('1 examen tombe seulement sur des jours fériés'),
        findsOneWidget,
      );
      expect(find.textContaining('« Oral de Noël » ·'), findsOneWidget);
      await tester.tap(confirm(), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(repository.published_, 0);
    });

    testWidgets('examen refusé par le serveur : la fenêtre revient et nomme', (
      tester,
    ) async {
      final repository = Calendar2026Repository(published: false)
        ..publishResults.add(
          const Left(
            CalendarRefusalFailure(
              CalendarRefusal.examOnHoliday,
              eventIds: ['Proclamation finale'],
            ),
          ),
        );
      await show(tester, repository: repository);
      await tester.tap(button('Publier'));
      await tester.pumpAndSettle();
      await tester.tap(confirm());
      await tester.pumpAndSettle();
      expect(
        find.textContaining('tombe seulement sur des jours fériés'),
        findsOneWidget,
      );
      expect(find.textContaining('« Proclamation finale » ·'), findsOneWidget);
      expect(repository.published_, 0);
    });

    testWidgets('changé ailleurs : relu, puis la seconde fois passe (AN15)', (
      tester,
    ) async {
      final repository = Calendar2026Repository(published: false)
        ..publishResults.add(
          const Left(CalendarRefusalFailure(CalendarRefusal.changed)),
        );
      await show(tester, repository: repository);
      await tester.tap(button('Publier'));
      await tester.pumpAndSettle();
      await tester.tap(confirm());
      await tester.pumpAndSettle();
      expect(find.textContaining('sur un autre poste'), findsOneWidget);
      expect(repository.refreshes, 1);
      await tester.tap(button('Publier'));
      await tester.pumpAndSettle();
      await tester.tap(confirm());
      await tester.pumpAndSettle();
      expect(repository.published_, 1);
    });
  });

  testWidgets('la barre reste en haut et répond pendant le défilement', (
    tester,
  ) async {
    final cubit = await show(tester, size: const Size(1440, 700));
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -450),
    );
    await tester.pumpAndSettle();
    final top = tester.getTopLeft(find.byType(CalendarToolbar)).dy;
    expect(top, inInclusiveRange(0, 40));
    await tester.tap(find.text('Année'));
    await tester.pumpAndSettle();
    expect(cubit.state.view, CalendarView.year);
  });

  testWidgets('au téléphone, la barre défile avec la page', (tester) async {
    await show(tester, size: const Size(360, 480));
    final top = tester.getTopLeft(find.byType(CalendarToolbar)).dy;
    final page = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    page.jumpTo(page.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byType(CalendarToolbar)).dy,
      closeTo(top - page.maxScrollExtent, 1),
    );
  });

  for (final view in CalendarView.values) {
    testAtReferenceFormats('brouillon repris, vue ${view.name}', (
      tester,
      format,
    ) async {
      final cubit = await show(
        tester,
        size: format.size,
        textScale: format.textScale,
        view: view,
        online: false,
        repository: Calendar2026Repository(
          published: false,
          twoRhythms: true,
          events: schoolEvents(verify: true),
        ),
      );
      expect(cubit.state.view, view);
    });
  }

  group('bornes de l’année (m3, m4)', () {
    testWidgets('« Ajouter » depuis le premier mois part de la rentrée', (
      tester,
    ) async {
      final cubit = await show(tester);
      cubit.showMonth(DateTime.utc(2026, 9));
      await tester.pumpAndSettle();
      await tester.tap(button('Ajouter un événement'));
      await tester.pumpAndSettle();
      expect(find.text('07/09/2026'), findsNWidgets(2));
    });

    testWidgets('un jour libre avant la rentrée n’ouvre rien', (tester) async {
      final cubit = await show(tester);
      cubit.showMonth(DateTime.utc(2026, 9));
      await tester.pumpAndSettle();
      final cells = tester.widgetList<CalendarMonthDayCell>(
        find.byType(CalendarMonthDayCell),
      );
      final before = cells.firstWhere((c) => c.day == DateTime.utc(2026, 9, 2));
      final after = cells.firstWhere((c) => c.day == DateTime.utc(2026, 9, 9));
      expect((before.canAdd, before.onTap), (false, null));
      expect(after.canAdd, isTrue);
    });

    testWidgets('téléphone : pas d’ajout un jour hors de l’année', (
      tester,
    ) async {
      final cubit = await show(tester, size: const Size(360, 1800));
      cubit.showDay(DateTime.utc(2026, 9, 2));
      await tester.pumpAndSettle();
      expect(find.textContaining('Ajouter le'), findsNothing);
      cubit.showDay(DateTime.utc(2026, 9, 9));
      await tester.pumpAndSettle();
      expect(find.textContaining('Ajouter le'), findsOneWidget);
    });
  });

  testWidgets('légende : lecteur d’écran et clavier (m5)', (tester) async {
    final semantics = tester.ensureSemantics();
    final cubit = await show(tester);
    final chip = find.bySemanticsLabel('Fériés, 9');
    expect(
      tester.getSemantics(chip),
      isSemantics(isButton: true, isToggled: true, hasTapAction: true),
    );
    tester.semantics.tap(find.semantics.byLabel('Fériés, 9'));
    await tester.pumpAndSettle();
    expect(cubit.state.hiddenNatures, {CalendarNature.publicHoliday});
    Focus.of(
      tester.element(
        find.descendant(
          of: find.byType(CalendarLegendChip).at(4),
          matching: find.text('Fériés'),
        ),
      ),
    ).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(cubit.state.hiddenNatures, isEmpty);
    semantics.dispose();
  });

  testWidgets('la case du jour dit son contenu et son état (m6)', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final cubit = await show(tester);
    expect(
      find.bySemanticsLabel(RegExp('27 décembre 2026, 1 élément, Aujourd')),
      findsOneWidget,
    );
    cubit.selectDay(DateTime.utc(2026, 12, 25));
    await tester.pumpAndSettle();
    final christmas = find.bySemanticsLabel(
      RegExp('25 décembre 2026, 2 éléments, Examens du 1er semestre, Noël'),
    );
    expect(
      tester.getSemantics(christmas),
      isSemantics(isSelected: true, isButton: true),
    );
    semantics.dispose();
  });

  testWidgets('supprimer : les enseignants, si le calendrier est publié '
      '(m10)', (tester) async {
    for (final published in [true, false]) {
      await show(
        tester,
        view: CalendarView.list,
        size: const Size(1440, 1600),
        repository: Calendar2026Repository(published: published),
      );
      await tester.tap(find.text('Assemblée générale'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Supprimer'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Les enseignants ne le verront plus.'),
        published ? findsOneWidget : findsNothing,
      );
      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('refus hors de l’année, événement inconnu ici : le motif (m12)', (
    tester,
  ) async {
    final repository = Calendar2026Repository(published: false)
      ..publishResults.add(
        const Left(
          CalendarRefusalFailure(
            CalendarRefusal.eventsOutOfYear,
            eventIds: ['ailleurs'],
          ),
        ),
      );
    await show(tester, repository: repository);
    await tester.tap(button('Publier'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Publier').last);
    await tester.pumpAndSettle();
    expect(find.byType(PublishCalendarDialog), findsNothing);
    expect(
      find.textContaining('Des événements sortent des dates du cadre'),
      findsOneWidget,
    );
  });
}
