import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/my_schools/data/my_schools_wire.dart';
import 'package:school_app_flutter/features/my_schools/domain/my_schools.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/schools_address.dart';
import 'package:school_app_flutter/features/my_schools/presentation/pages/my_schools_page.dart';

import '../my_schools_samples.dart';
import 'my_schools_harness.dart';

/// Tient l'adresse, comme le routeur.
class _Host extends StatefulWidget {
  final SchoolsAddress address;

  const _Host(this.address, {super.key});

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late var address = widget.address;

  @override
  Widget build(BuildContext context) => MySchoolsPage(
    now: () => DateTime.utc(2026, 12, 11, 9),
    // Par l'adresse écrite : ce qui n'y tient pas se perdrait ici aussi.
    address: SchoolsAddress.of(Uri.parse(address.location)),
    onAddress: (a) => setState(() => address = a),
  );
}

void main() {
  setUpAll(loadFonts);

  const onDashboard = SchoolsAddress(tab: SchoolsTab.dashboard);
  const onSheet = SchoolsAddress(sheetId: 'go');

  MySchoolsBench full() => MySchoolsBench()
    ..repository.figures = Right(
      Dated(MySchoolsWire.dashboard(fullDashboardJson())),
    );

  SchoolsAddress addressOf(WidgetTester tester) =>
      tester.state<_HostState>(find.byType(_Host)).address;

  Future<void> tapText(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  for (final MapEntry(key: name, value: size) in kFormats.entries) {
    for (final scale in [1.0, 1.3]) {
      testWidgets('tableau de bord : $name, texte ×$scale', (tester) async {
        final bench = full();
        await bench.pump(
          tester,
          const _Host(onDashboard),
          size: size,
          scale: scale,
        );
        expect(tester.takeException(), isNull);
        expect(find.text('Comparer les écoles'), findsOneWidget);
      });

      testWidgets('fiche : $name, texte ×$scale', (tester) async {
        final bench = full();
        await bench.pump(
          tester,
          const _Host(onSheet),
          size: size,
          scale: scale,
        );
        expect(tester.takeException(), isNull);
        expect(find.text('Entrer dans l\'école'), findsOneWidget);
        if (scale == 1) await bench.shoot(tester, 'fiche-$name');
      });
    }
  }

  testWidgets('captures en pied', (tester) async {
    for (final (name, width, height) in [
      ('poste', 1280.0, 2900.0),
      ('telephone', 360.0, 4600.0),
    ]) {
      final bench = full();
      await bench.pump(
        tester,
        _Host(onDashboard, key: ValueKey(name)),
        size: Size(width, height),
      );
      await bench.shoot(tester, 'tableau-$name');
      await bench.pump(
        tester,
        _Host(onSheet, key: ValueKey('fiche $name')),
        size: Size(width, 1600),
      );
      await bench.shoot(tester, 'fiche-pied-$name');
    }
  });

  testWidgets('la pastille des points mène au tableau de bord', (tester) async {
    await full().pump(tester, const _Host(SchoolsAddress()));
    await tester.tap(find.text('10 points à traiter, dont 3 urgents'));
    await tester.pumpAndSettle();
    expect(find.text('À traiter dans vos écoles'), findsOneWidget);
    expect(addressOf(tester).tab, SchoolsTab.dashboard);
  });

  testWidgets('à traiter : urgences d abord, sept lignes, le reste à la '
      'demande ; un constat sans bouton', (tester) async {
    await full().pump(tester, const _Host(onDashboard));
    double top(String text) => tester.getTopLeft(find.text(text).first).dy;
    expect(
      top('Incident grave signalé le 09/12'),
      lessThan(top('Recouvrement à 47 %')),
    );
    expect(top('Recouvrement à 47 %'), lessThan(top('2 dépenses à valider')));
    // Sept points, dont la caisse d'hier qui ne s'ouvre pas.
    expect(find.text('Ouvrir'), findsNWidgets(6));
    await tapText(tester, find.text('Voir les 3 autres'));
    expect(find.text('Ouvrir'), findsNWidgets(9));
    await tapText(tester, find.text('Réduire'));
    expect(find.text('Ouvrir'), findsNWidgets(6));
  });

  testWidgets('un thème filtre et s écrit dans l adresse', (tester) async {
    await full().pump(tester, const _Host(onDashboard));
    await tapText(tester, find.text('Pédagogie').first);
    expect(addressOf(tester).theme, IssueTheme.pedagogy);
    expect(find.text('2 dépenses à valider'), findsNothing);
    expect(find.text('Incident grave signalé le 09/12'), findsOneWidget);
  });

  testWidgets('« Ouvrir » demande l école du point', (tester) async {
    final bench = full();
    await bench.pump(tester, const _Host(onDashboard));
    await tapText(tester, find.text('Ouvrir').at(1));
    // La deuxième ligne ouvrable : la paie de Ngaliema.
    expect(bench.entered, ['ng']);
  });

  testWidgets('les totaux gardent les monnaies à part', (tester) async {
    await full().pump(tester, const _Host(onDashboard));
    String plain(String s) => s.replaceAll(RegExp('[\u00a0\u202f]'), ' ');
    final texts = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => plain(t.data ?? ''))
        .toSet();
    expect(
      texts,
      containsAll(['27 060 \$', '3 923 000 FC', '64 % \$ · 71 % FC']),
    );
    expect(find.text('Encaissé en décembre (au 11)'), findsOneWidget);
    expect(find.text('1 caisse non clôturée'), findsOneWidget);
  });

  testWidgets('la grille se trie et retient son tri', (tester) async {
    await full().pump(tester, const _Host(onDashboard));
    double row(String name) => tester
        .getTopLeft(
          find.descendant(
            of: find.byWidgetPredicate(
              (w) => w.runtimeType.toString() == 'CompareNames',
            ),
            matching: find.text(name),
          ),
        )
        .dy;
    expect(row('Limete'), lessThan(row('Gombe')));
    await tapText(tester, find.text('Effectif'));
    expect(row('Kintambo'), lessThan(row('Limete')));
    expect(addressOf(tester).sort.ascending, isTrue);
  });

  testWidgets('une rubrique interdite n a ni total, ni colonne, ni panneau', (
    tester,
  ) async {
    // Le jeu réduit : effectif, recouvrement et caisses seulement.
    await MySchoolsBench().pump(tester, const _Host(onDashboard));
    expect(tester.takeException(), isNull);
    expect(find.text('Personnel'), findsNothing);
    expect(find.text('Dépenses'), findsNothing);
    expect(find.text('Encaissements mois par mois'), findsNothing);
    expect(find.text('Réussite par école'), findsNothing);
    expect(find.text('Effectif'), findsOneWidget);
  });

  testWidgets('changer de période redemande les chiffres', (tester) async {
    final bench = full();
    await bench.pump(tester, const _Host(onDashboard));
    bench.repository.figures = Right(
      Dated(
        MySchoolsWire.dashboard(fullDashboardJson(period: 'PREVIOUS_MONTH')),
      ),
    );
    await tapText(tester, find.text('Novembre'));
    expect(find.text('Encaissé en novembre'), findsOneWidget);
    expect(bench.cubit.state.period, CollectionPeriod.previousMonth);
    // Le sélecteur garde les points du mois en cours.
    expect(
      bench.cubit.state.dashboard?.value.period,
      CollectionPeriod.currentMonth,
    );
  });

  testWidgets('une période en panne se réessaie', (tester) async {
    final bench = full();
    await bench.pump(tester, const _Host(onDashboard));
    bench.repository.figures = const Left(ServerFailure());
    await tapText(tester, find.text('Novembre'));
    expect(find.text('Comparer les écoles'), findsNothing);
    bench.repository.figures = Right(
      Dated(MySchoolsWire.dashboard(fullDashboardJson())),
    );
    await tapText(tester, find.text('Réessayer'));
    expect(find.text('Comparer les écoles'), findsOneWidget);
  });

  testWidgets('la fiche s ouvre, Échap la ferme et rend la page', (
    tester,
  ) async {
    await full().pump(tester, const _Host(SchoolsAddress()));
    await tapText(tester, find.text('Fiche').first);
    expect(find.text('Direction de l\'école'), findsOneWidget);
    expect(addressOf(tester).sheetId, 'go');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Direction de l\'école'), findsNothing);
    expect(addressOf(tester).sheetId, isNull);
  });

  testWidgets('une adresse qui nomme une école fermée n ouvre rien', (
    tester,
  ) async {
    await full().pump(tester, const _Host(SchoolsAddress(sheetId: 'zz')));
    expect(find.text('Entrer dans l\'école'), findsNothing);
    expect(find.text('Bonjour, Junior'), findsOneWidget);
  });
}
