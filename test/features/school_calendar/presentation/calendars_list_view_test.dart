import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/core/widgets/eteelo_error_result.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_records.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_state.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/list/calendar_card.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/list/calendar_menu.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/list/calendars_list_actions.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/list/calendars_list_view.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/list/timeline_step.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/overlays/calendar_online_dialogs.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../../../test_helpers/reference_formats.dart';
import 'calendars_demo.dart';
import 'fake_calendar_repository.dart';

/// Ce que l'écran a demandé, dans l'ordre.
final _asked = <String>[];

CalendarsListActions _actions() => CalendarsListActions(
  create: ({year}) => _asked.add('create ${year ?? ''}'.trim()),
  open: (c, {verifyOnly = false}) =>
      _asked.add('open ${c.yearLabel}${verifyOnly ? ' verify' : ''}'),
  openElement: (c, e) => _asked.add('element ${e.title}'),
  duplicate: (c) => _asked.add('duplicate ${c.yearLabel}'),
  publish: (c) => _asked.add('publish ${c.yearLabel}'),
  deleteDraft: (c) => _asked.add('delete ${c.yearLabel}'),
  retry: () => _asked.add('retry'),
  dismissOrphans: () => _asked.add('dismiss'),
);

Future<SchoolCalendarState> _stateOf(
  DemoCalendars repo, {
  DateTime? today,
  bool pull = false,
}) async {
  final cubit = await repo.cubit(today: today, pull: pull);
  final state = cubit.state;
  await cubit.close();
  return state;
}

Future<void> _pump(
  WidgetTester tester,
  SchoolCalendarState state, {
  bool online = true,
  bool direction = true,
  DateTime? lastSync,
  Size? window = const Size(1280, 1400),
}) async {
  _asked.clear();
  if (window != null) setTestWindow(tester, window);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      locale: const Locale('fr'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, page) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: page!,
      ),
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: CalendarsListView(
            state: state,
            actions: _actions(),
            online: online,
            canSeeDrafts: direction,
            canPublish: direction,
            lastSync: lastSync,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('CA1 : l’anneau et la ligne de l’année en vigueur', (
    tester,
  ) async {
    await _pump(tester, await _stateOf(DemoCalendars()));
    expect(find.text('36%'), findsOneWidget);
    expect(find.text('En vigueur'), findsOneWidget);
    expect(
      find.text(
        'Semaine 16 sur 44 · 7 sept. 2026 → 9 juil. 2027 · '
        'publié le 24 août 2026',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Ouvrir le calendrier'));
    await tester.tap(find.text('Nouveau calendrier'));
    expect(_asked, ['open 2026-2027', 'create']);
  });

  group('CA2 : les tuiles', () {
    testWidgets(
      'examens en cours, examen nommé en période, J−4, 7 à vérifier',
      (tester) async {
        await _pump(tester, await _stateOf(DemoCalendars()));
        // En ce moment, la tuile Période (l'examen y dit où l'on en est), la
        // frise.
        expect(find.text('Examens du 1er semestre'), findsNWidgets(3));
        expect(find.text('21 → 30 déc.'), findsOneWidget);
        expect(find.text('Hors période'), findsNothing);
        expect(find.text('J−4'), findsOneWidget);
        expect(find.text('7'), findsOneWidget);
        expect(find.text('dates reprises, année prochaine'), findsOneWidget);
      },
    );

    testWidgets('un jour ordinaire : cours normaux et P3', (tester) async {
      await _pump(
        tester,
        await _stateOf(DemoCalendars(), today: DateTime(2027, 1, 20)),
      );
      expect(find.text('Cours normaux'), findsOneWidget);
      expect(find.text('P3 · 2e semestre'), findsOneWidget);
      expect(find.text("jusqu'au 26 mars"), findsOneWidget);
      expect(find.text('ni examen ni congé à venir'), findsOneWidget);
    });

    testWidgets('un dimanche sans élément : pas de cours', (tester) async {
      await _pump(
        tester,
        await _stateOf(DemoCalendars(), today: DateTime(2027, 1, 24)),
      );
      expect(find.text('Pas de cours'), findsOneWidget);
    });

    testWidgets('CA6 : « À vérifier » ouvre le brouillon filtré', (
      tester,
    ) async {
      await _pump(tester, await _stateOf(DemoCalendars()));
      await tester.tap(find.text('7'));
      expect(_asked, ['open 2027-2028 verify']);
    });
  });

  testWidgets('CA3 : la frise range les rendez-vous et ouvre leur détail', (
    tester,
  ) async {
    await _pump(tester, await _stateOf(DemoCalendars()));
    final steps = tester
        .widgetList<TimelineStep>(find.byType(TimelineStep))
        .map((s) => s.element.title)
        .toList();
    expect(steps.take(5), [
      'Examens du 1er semestre',
      'Vacances de Noël et Nouvel An',
      'Nouvel An',
      "Martyrs de l'indépendance",
      'Héros nationaux',
    ]);
    expect(find.text('En cours'), findsOneWidget);
    expect(find.text('Dans 4 jours'), findsOneWidget);
    expect(find.text('Congés · 11 j'), findsOneWidget);
    await tester.tap(find.text('Nouvel An'));
    expect(_asked, ['element Nouvel An']);
  });

  testWidgets('CA3 : les flèches avancent d’une carte et reviennent', (
    tester,
  ) async {
    await _pump(
      tester,
      await _stateOf(DemoCalendars()),
      window: const Size(800, 1280),
    );
    final first = find.byType(TimelineStep).first;
    final start = tester.getTopLeft(first).dx;
    await tester.tap(find.byTooltip('Rendez-vous suivants'));
    await tester.pump();
    expect(tester.getTopLeft(first).dx, start - 236);
    await tester.tap(find.byTooltip('Rendez-vous précédents'));
    await tester.pump();
    expect(tester.getTopLeft(first).dx, start);
  });

  testWidgets('CA5 : à venir, archives repliées, pastilles et pied', (
    tester,
  ) async {
    await _pump(tester, await _stateOf(DemoCalendars()));
    expect(find.text('À venir'), findsOneWidget);
    expect(find.text('2025-2026'), findsNothing);
    expect(find.text('7 à vérifier'), findsOneWidget);
    expect(find.text('Cadre national attendu'), findsOneWidget);
    expect(
      find.text('Modifié il y a 3 jours · 10 éléments internes'),
      findsOneWidget,
    );
    await tester.tap(find.text('Afficher'));
    await tester.pumpAndSettle();
    expect(find.text('Masquer'), findsOneWidget);
    expect(find.byType(CalendarCard), findsNWidgets(4));
    expect(find.text('Archivé'), findsNWidgets(3));
    await tester.tap(find.text('2025-2026'));
    expect(_asked, ['open 2025-2026']);
  });

  group('le menu « ⋮ »', () {
    testWidgets('un brouillon se supprime et ne se duplique pas', (
      tester,
    ) async {
      await _pump(tester, await _stateOf(DemoCalendars()));
      await tester.tap(find.byIcon(Icons.more_vert_rounded));
      await tester.pumpAndSettle();
      expect(find.textContaining('Dupliquer pour'), findsNothing);
      await tester.tap(find.text('Supprimer le brouillon'));
      expect(_asked, ['delete 2027-2028']);
      // L'année suivante est prise : pas d'astuce.
      expect(find.textContaining('Astuce'), findsNothing);
    });

    testWidgets('l’année suivante libre : l’astuce porte le geste', (
      tester,
    ) async {
      final repo = DemoCalendars();
      repo.calendars = [repo.calendars.first, repo.calendars[2]];
      await _pump(tester, await _stateOf(repo));
      await tester.tap(find.text('Dupliquer pour 2027-2028'));
      expect(_asked, ['duplicate 2026-2027']);
    });
  });

  testWidgets('DR2 : un enseignant ne voit ni brouillon ni geste', (
    tester,
  ) async {
    await _pump(tester, await _stateOf(DemoCalendars()), direction: false);
    expect(find.text('2027-2028'), findsNothing);
    expect(find.text('À venir'), findsNothing);
    expect(find.text('Nouveau calendrier'), findsNothing);
    expect(find.text('À VÉRIFIER'), findsNothing);
    expect(find.byIcon(Icons.more_vert_rounded), findsNothing);
    expect(find.text('Ouvrir le calendrier'), findsOneWidget);
  });

  testWidgets('CA13 : hors ligne, mêmes chiffres et aucun geste en ligne', (
    tester,
  ) async {
    await _pump(
      tester,
      await _stateOf(DemoCalendars()),
      online: false,
      lastSync: DateTime(2026, 12, 26, 18, 5),
    );
    expect(find.text('36%'), findsOneWidget);
    expect(find.textContaining('Hors ligne.'), findsOneWidget);
    expect(
      find.textContaining('Dernière synchronisation : 26 déc. 2026 à 18:05'),
      findsOneWidget,
    );
    expect(find.text('Nouveau calendrier'), findsNothing);
    expect(find.byType(PopupMenuButton<void>), findsNothing);
    expect(find.byType(CalendarMenu), findsWidgets);
  });

  group('CA14 : les états', () {
    testWidgets('chargement : le bandeau reste, le lecteur l’annonce', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, SchoolCalendarState(today: d(2026, 12, 27)));
      expect(find.text('Calendriers scolaires'), findsOneWidget);
      expect(find.text('Nouveau calendrier'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Chargement du calendrier scolaire'),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('vide : créer le calendrier de l’année en cours', (
      tester,
    ) async {
      final repo = DemoCalendars()..calendars = [];
      await _pump(tester, await _stateOf(repo));
      expect(find.text('Aucun calendrier scolaire'), findsOneWidget);
      await tester.tap(find.text('Créer le calendrier 2026-2027'));
      expect(_asked, ['create 2026-2027']);
    });

    testWidgets('vide pour un enseignant : aucun bouton', (tester) async {
      final repo = DemoCalendars()..calendars = [];
      await _pump(tester, await _stateOf(repo), direction: false);
      expect(find.text('Aucun calendrier scolaire'), findsOneWidget);
      expect(find.textContaining('Créer le calendrier'), findsNothing);
    });

    for (final (failure, title, action) in const [
      (NetworkFailure(), 'Pas de connexion', 'Réessayer'),
      (AuthFailure(), 'Session expirée', 'Se reconnecter'),
      (UnauthorizedFailure(), 'Accès refusé', "Contacter l'administrateur"),
      (ServerFailure(), 'Erreur du serveur', 'Réessayer'),
    ]) {
      testWidgets('erreur : $title', (tester) async {
        final repo = DemoCalendars()
          ..calendars = []
          ..refreshFailure = failure;
        await _pump(tester, await _stateOf(repo, pull: true));
        expect(find.byType(EteeloErrorResult), findsOneWidget);
        expect(find.text(title), findsOneWidget);
        expect(find.text(action), findsOneWidget);
        expect(
          find.text('Réessayer'),
          action == 'Réessayer' ? findsOneWidget : findsNothing,
        );
        if (action == 'Réessayer') {
          await tester.tap(find.text(action));
          expect(_asked, ['retry']);
        }
      });
    }
  });

  testWidgets('CA15 : un ajout refusé se lit, puis s’écarte', (tester) async {
    final repo = DemoCalendars()
      ..orphans = [
        SchoolEventRecord(
          element: DemoCalendars.element(
            'Fête des parents',
            CalendarNature.schoolLife,
            d(2028, 5, 12),
            d(2028, 5, 12),
            national: false,
          ),
          calendarId: 'gone',
          clientUpdatedAtMs: 1,
          syncState: RecordSyncState.failed,
        ),
      ];
    await _pump(tester, await _stateOf(repo));
    expect(find.textContaining('son brouillon a été supprimé'), findsOneWidget);
    expect(find.textContaining('Fête des parents'), findsOneWidget);
    await tester.tap(find.text('Écarter'));
    expect(_asked, ['dismiss']);

    // Un enseignant ne le voit pas, et ne peut donc pas l'écarter.
    await _pump(tester, await _stateOf(repo), direction: false);
    expect(find.text('Écarter'), findsNothing);
  });

  testWidgets('des dates pas encore descendues se disent', (tester) async {
    await _pump(tester, await _stateOf(DemoCalendars()..partial = true));
    expect(find.textContaining('Des dates peuvent manquer'), findsOneWidget);
    await tester.tap(find.text('Réessayer'));
    expect(_asked, ['retry']);
  });

  test('« Dupliquer » ne compte que ce que le serveur reprend', () {
    SchoolEventRecord record(
      CalendarElement element, {
      RecordSyncState state = RecordSyncState.synced,
      bool known = true,
    }) => SchoolEventRecord(
      element: element,
      calendarId: 'c',
      clientUpdatedAtMs: 1,
      syncState: state,
      knownToServer: known,
    );
    final party = DemoCalendars.element(
      'Fête',
      CalendarNature.schoolLife,
      d(2026, 10, 1),
      d(2026, 10, 1),
      national: false,
    );
    expect(
      DuplicateCalendarDialog.countOf([
        record(party),
        record(party, state: RecordSyncState.failed),
        record(party, state: RecordSyncState.failed, known: false),
        record(party.withReplaces('national')),
      ], DuplicateCalendarDialog.eventNatures),
      2,
    );
  });

  testAtReferenceFormats('la liste, archives dépliées', (tester, format) async {
    await _pump(tester, await _stateOf(DemoCalendars()), window: null);
    await tester.ensureVisible(find.text('Afficher'));
    await tester.tap(find.text('Afficher'));
    await tester.pumpAndSettle();
    expect(find.text('2023-2024'), findsOneWidget);
  });
}
