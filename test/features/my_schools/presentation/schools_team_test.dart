import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/geo/address_geo_catalog.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/features/my_schools/data/my_schools_wire.dart';
import 'package:school_app_flutter/features/my_schools/domain/my_schools.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_look.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_texts.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_tones.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/schools_address.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/schools_list_query.dart';

import 'package:school_app_flutter/features/my_schools/presentation/widgets/new_school_popin.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../my_schools_samples.dart';
import 'my_schools_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await loadFonts();
    // Hors de l'horloge de test : la lecture d'un fichier n'y finit pas.
    await AddressGeoCatalog.load();
  });

  MySchoolsBench team({int count = 24}) => MySchoolsBench()
    ..repository.list = Right(
      Dated(MySchoolsWire.list(teamSchoolsJson(count: count))),
    )
    ..repository.figures = Right(
      Dated(MySchoolsWire.dashboard(teamDashboardJson(count: count))),
    );

  const cards = SchoolsAddress(
    list: SchoolsListQuery(layout: SchoolsLayout.cards),
  );

  for (final MapEntry(key: name, value: size) in kFormats.entries) {
    for (final scale in [1.0, 1.3]) {
      testWidgets('liste : $name, texte ×$scale', (tester) async {
        final bench = team();
        await bench.pump(
          tester,
          const PageHost(SchoolsAddress()),
          size: size,
          scale: scale,
        );
        expect(tester.takeException(), isNull);
        expect(find.text('Nouvelle école'), findsOneWidget);
      });
      testWidgets('tableau équipe : $name, texte ×$scale', (tester) async {
        final bench = team();
        await bench.pump(
          tester,
          const PageHost(SchoolsAddress(tab: SchoolsTab.dashboard)),
          size: size,
          scale: scale,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('captures en pied', (tester) async {
    for (final (name, address, width, height) in [
      ('liste-poste', const SchoolsAddress(), 1280.0, 2060.0),
      ('liste-telephone', const SchoolsAddress(), 360.0, 4200.0),
      ('cartes-poste', cards, 1280.0, 3940.0),
      (
        'tableau-equipe',
        const SchoolsAddress(tab: SchoolsTab.dashboard),
        1280.0,
        4000.0,
      ),
      ('fiche-equipe', const SchoolsAddress(sheetId: 's0'), 1280.0, 1600.0),
    ]) {
      final bench = team();
      await bench.pump(
        tester,
        PageHost(address, key: ValueKey(name)),
        size: Size(width, height),
      );
      await bench.shoot(tester, name);
    }
  });

  testWidgets('l équipe voit la dernière saisie, jamais son rôle', (
    tester,
  ) async {
    await team().pump(tester, const PageHost(SchoolsAddress()));
    expect(find.text('Dernière saisie'), findsOneWidget);
    expect(find.textContaining('Vous :'), findsNothing);
    expect(find.text('Équipe ETEELO'), findsWidgets);
  });

  testWidgets('une carte de l équipe dit qui dirige et la dernière saisie', (
    tester,
  ) async {
    await team().pump(
      tester,
      const PageHost(
        SchoolsAddress(list: SchoolsListQuery(layout: SchoolsLayout.cards)),
      ),
    );
    expect(find.textContaining('Direction : '), findsWidgets);
    expect(find.text('Dernière saisie'), findsWidgets);
    expect(find.text('Caisse'), findsNothing);
    final calm = tester.widget<Text>(find.text('Rien à traiter').first);
    expect(calm.style?.color, SchoolTone.good.ink);
  });

  testWidgets('la recherche ignore accents et casse, et trouve la direction', (
    tester,
  ) async {
    await team().pump(tester, const PageHost(SchoolsAddress()));
    await tester.enterText(find.byType(TextField).first, 'ECOLE 3');
    await tester.pumpAndSettle();
    expect(find.text('École 3'), findsOneWidget);
    expect(find.text('École 4'), findsNothing);
    await tester.enterText(find.byType(TextField).first, 'kitenge');
    await tester.pumpAndSettle();
    expect(find.text('École 0'), findsOneWidget);
    expect(find.text('École 3'), findsNothing);
  });

  testWidgets('sans résultat, on efface les filtres', (tester) async {
    await team().pump(tester, const PageHost(SchoolsAddress()));
    await tester.enterText(find.byType(TextField).first, 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('Aucune école ne correspond'), findsOneWidget);
    await tester.tap(find.text('Effacer les filtres'));
    await tester.pumpAndSettle();
    expect(find.text('École 0'), findsOneWidget);
    expect(find.text('zzz'), findsNothing);
  });

  testWidgets('une puce d état filtre, son nombre est juste', (tester) async {
    await team().pump(tester, const PageHost(SchoolsAddress()));
    // Une école sur douze est à l'arrêt : 0 et 12.
    await tester.tap(find.text('À l\'arrêt').first);
    await tester.pumpAndSettle();
    expect(find.text('École 0'), findsOneWidget);
    expect(find.text('École 12'), findsOneWidget);
    expect(find.text('École 1'), findsNothing);
  });

  testWidgets('au-delà de 25 écoles, des pages', (tester) async {
    await team(count: 27).pump(
      tester,
      const PageHost(
        SchoolsAddress(list: SchoolsListQuery(order: SchoolsOrder.headcount)),
      ),
    );
    expect(find.text('1–25 sur 27 écoles'), findsOneWidget);
    await tester.ensureVisible(find.text('2').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('2').last);
    await tester.pumpAndSettle();
    expect(find.text('26–27 sur 27 écoles'), findsOneWidget);
    // Une école de moins par ligne que d'élèves : les deux plus petites.
    expect(find.text('École 26'), findsOneWidget);
  });

  test('une dernière saisie se dit en heures, puis en jours', () async {
    final l10n = await AppLocalizations.delegate.load(const Locale('fr'));
    final asOf = SchoolTime.wallClock(DateTime.utc(2026, 12, 11, 9));
    String said(DateTime at) => SchoolTexts.since(at, asOf, l10n);
    expect(said(DateTime.utc(2026, 12, 11, 8, 30)), "à l'instant");
    expect(said(DateTime.utc(2026, 12, 10, 11)), 'il y a 22 h');
    expect(said(DateTime.utc(2026, 12, 10, 8)), 'hier');
    expect(said(DateTime.utc(2026, 12, 9, 15)), 'il y a 2 jours');
    expect(SchoolTexts.since(null, asOf, l10n), '—');
  });

  test('les initiales prennent ce que le nom a de propre', () {
    String initials(String name) =>
        SchoolLook.of([MySchool(id: 'x', name: name)]).values.single.initials;
    expect(initials('Complexe scolaire Eteelo · Gombe'), 'GO');
    expect(initials('École Bonne Espérance'), 'BE');
    expect(initials('École Les Étoiles'), 'ÉT');
    expect(initials('École La Lumière'), 'LU');
    expect(initials('École primaire'), 'PR');
  });

  test('tri : les urgences d abord, puis le nom', () {
    final listing = SchoolsListing(
      MySchoolsWire.list(teamSchoolsJson(count: 6)),
      MySchoolsWire.dashboard(teamDashboardJson(count: 6)),
      const SchoolsListQuery(),
    );
    expect(listing.order, SchoolsOrder.todo);
    expect(listing.all.first.id, 's0');
    expect(listing.provinces, ['Funa', 'Kinshasa-Lukunga']);
  });

  test('l adresse rend tout ce qu elle a pris', () {
    const address = SchoolsAddress(
      tab: SchoolsTab.dashboard,
      period: CollectionPeriod.sinceStart,
      theme: IssueTheme.usage,
      sheetId: 's3',
      list: SchoolsListQuery(
        search: 'été & co',
        province: 'Kinshasa-Funa',
        state: SchoolState.stopped,
        order: SchoolsOrder.idle,
        layout: SchoolsLayout.cards,
        page: 2,
      ),
    );
    expect(SchoolsAddress.of(Uri.parse(address.location)), address);
    expect(
      SchoolsAddress.of(Uri.parse('/ecoles?onglet=x&page=-4&tri=zz.croissant')),
      isA<SchoolsAddress>()
          .having((a) => a.tab, 'onglet', SchoolsTab.schools)
          .having((a) => a.list.page, 'page', 1),
    );
  });

  testWidgets('le tableau de bord de l équipe compte par province et montre '
      'l usage', (tester) async {
    await team().pump(
      tester,
      const PageHost(SchoolsAddress(tab: SchoolsTab.dashboard)),
    );
    expect(find.textContaining('Par province éducationnelle'), findsOneWidget);
    expect(find.text('Écoles clientes'), findsWidgets);
    expect(find.text('Usage'), findsWidgets);
  });

  testWidgets('la province du tableau de bord se demande au serveur', (
    tester,
  ) async {
    final bench = team();
    await bench.pump(
      tester,
      const PageHost(
        SchoolsAddress(
          tab: SchoolsTab.dashboard,
          list: SchoolsListQuery(province: 'Funa'),
        ),
      ),
    );
    expect(bench.repository.asked.last, (
      CollectionPeriod.currentMonth,
      'Funa',
    ));
    expect(find.text('Province éducationnelle'), findsOneWidget);
    // Un promoteur n'a pas ce choix : l'adresse ne filtre pas ses chiffres.
    final member = MySchoolsBench();
    await member.pump(
      tester,
      const PageHost(
        SchoolsAddress(
          tab: SchoolsTab.dashboard,
          list: SchoolsListQuery(province: 'Funa'),
        ),
        key: ValueKey('membre'),
      ),
    );
    expect(member.repository.asked.every((a) => a.$2 == null), isTrue);
    expect(find.text('Province éducationnelle'), findsNothing);
  });

  testWidgets('une province sans école se lit sans erreur', (tester) async {
    final bench = team();
    bench.repository.figures = Right(
      Dated(
        MySchoolsWire.dashboard({
          ...teamDashboardJson(),
          'schools': <Object?>[],
          'totals': {
            'money': [
              {'currency': 'CDF'},
              {'currency': 'USD'},
            ],
          },
        }),
      ),
    );
    await bench.pump(
      tester,
      const PageHost(SchoolsAddress(tab: SchoolsTab.dashboard)),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Province éducationnelle'), findsOneWidget);
  });

  testWidgets('« Administrer » : l équipe, ou le promoteur de l école', (
    tester,
  ) async {
    final bench = team();
    await bench.pump(tester, const PageHost(SchoolsAddress(sheetId: 's0')));
    await tester.tap(find.text('Administrer'));
    await tester.pumpAndSettle();
    expect(bench.entered, ['s0']);
    await MySchoolsBench().pump(
      tester,
      const PageHost(SchoolsAddress(sheetId: 'go'), key: ValueKey('membre')),
    );
    // À Gombe, ce compte est directeur ; à Limete, promoteur.
    expect(find.text('Administrer'), findsNothing);
    expect(find.text('Nouvelle école'), findsNothing);
    await MySchoolsBench().pump(
      tester,
      const PageHost(SchoolsAddress(sheetId: 'li'), key: ValueKey('promoteur')),
    );
    expect(find.text('Administrer'), findsOneWidget);
  });

  group('nouvelle école', () {
    Future<void> fill(WidgetTester tester) async {
      await tester.tap(find.text('Nouvelle école'));
      await tester.pumpAndSettle();
      final fields = find.descendant(
        of: find.byType(NewSchoolPopin),
        matching: find.byType(EditableText),
      );
      // Nom, adresse, téléphone, e-mail, nom, prénom, e-mail, mot de passe.
      for (final (index, text) in [
        'École neuve',
        'Avenue 1',
        '816939060',
        'ecole@example.test',
        'Banza',
        'Paul',
        'paul@example.test',
        'provisoire1',
      ].indexed) {
        await tester.enterText(fields.at(index), text);
      }
      for (final index in [0, 1]) {
        final select = tester.widget<EteeloSelectInput<String>>(
          find
              .descendant(
                of: find.byType(NewSchoolPopin),
                matching: find.byWidgetPredicate(
                  (w) => w is EteeloSelectInput<String>,
                ),
              )
              .at(index),
        );
        select.onChanged(select.items.first.value);
        await tester.pumpAndSettle();
      }
    }

    testWidgets('crée puis entre dans l école', (tester) async {
      final bench = team();
      await bench.pump(tester, const PageHost(SchoolsAddress()));
      await fill(tester);
      await bench.shoot(tester, 'nouvelle-ecole');
      await tester.tap(find.text('Créer l\'école'));
      await tester.pumpAndSettle();
      final created = bench.repository.created.single;
      expect(created.name, 'École Neuve');
      expect(created.headEmail, 'paul@example.test');
      expect(created.municipality, isNotEmpty);
      expect(bench.entered, ['neuve']);
    });

    testWidgets('sans réponse, on prévient qu elle existe peut-être', (
      tester,
    ) async {
      final bench = team()
        ..repository.creation = const Left(NetworkFailure('coupé'));
      await bench.pump(tester, const PageHost(SchoolsAddress()));
      await fill(tester);
      await tester.tap(find.text('Créer l\'école'));
      await tester.pumpAndSettle();
      expect(find.textContaining('existe peut-être déjà'), findsOneWidget);
      expect(bench.entered, isEmpty);
    });
  });
}
