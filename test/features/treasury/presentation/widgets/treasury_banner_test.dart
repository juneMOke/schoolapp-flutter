import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_dashboard.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/banner/treasury_banner.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/banner/treasury_offline_band.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/banner/treasury_tiles.dart';

import '../../../../test_helpers/reference_formats.dart';
import '../../treasury_fixtures.dart';

TreasuryOverview _overview({int? unclosed = 1, bool? closable = true}) {
  final base = treasuryOverview();
  return TreasuryOverview(
    businessDate: base.businessDate,
    academicYear: base.academicYear,
    registers: base.registers,
    unclosedPastDays: unclosed,
    closableToday: closable,
  );
}

Future<void> _pump(
  WidgetTester tester,
  TreasuryOverview overview, {
  bool offline = false,
  bool elsewhere = false,
  List<String>? taps,
}) async {
  await tester.pumpWidget(
    treasuryHost(
      Column(
        children: [
          TreasuryBanner(
            title: 'Combien avons-nous en caisse ?',
            subtitle: 'Situation au 22/10/2026',
            yearName: '2026-2027',
            offline: offline,
            readAt: DateTime(2026, 10, 21, 14, 32),
            tiles: LayoutBuilder(
              builder: (context, box) => TreasuryTiles(
                overview: overview,
                width: box.maxWidth,
                offline: offline,
                elsewhere: elsewhere,
                onRegister: (id) => taps?.add(id),
                onDay: () => taps?.add('day'),
                onReports: () => taps?.add('reports'),
              ),
            ),
          ),
          if (offline)
            TreasuryOfflineBand(
              readAt: DateTime(2026, 10, 21, 14, 32),
              pending: 2,
            ),
        ],
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testAtReferenceFormats('le bandeau et ses quatre tuiles', (tester, _) async {
    final taps = <String>[];
    await _pump(tester, _overview(), taps: taps);
    expect(tester.takeException(), isNull);
    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.text('À jour'), findsOneWidget);
    expect(find.textContaining('à clôturer'), findsWidgets);
    expect(find.textContaining('clôturée à 17:45'), findsOneWidget);
    for (final tile in ['1 / 2', 'journée passée non clôturée']) {
      await tester.ensureVisible(find.text(tile));
      await tester.tap(find.text(tile));
    }
    expect(taps, ['day', 'reports']);
  });

  testWidgets('dimanche, rien n’est « à clôturer »', (tester) async {
    await _pump(tester, _overview(closable: false));
    expect(find.textContaining('à clôturer'), findsNothing);
    expect(find.textContaining('compte pour lundi'), findsOneWidget);
  });

  testWidgets('un serveur plus ancien : pas de tuile des rapports', (
    tester,
  ) async {
    await _pump(tester, _overview(unclosed: null));
    expect(find.textContaining('rovisoires'), findsNothing);
  });

  testWidgets('un autre jour affiché : la tuile dit « Aujourd’hui »', (
    tester,
  ) async {
    await _pump(tester, _overview(), elsewhere: true);
    expect(find.textContaining("Aujourd'hui"), findsOneWidget);
  });

  testWidgets('hors ligne : l’âge des chiffres et les envois à part', (
    tester,
  ) async {
    await _pump(tester, _overview(), offline: true);
    expect(find.textContaining('chiffres de 21/10 à'), findsOneWidget);
    expect(find.text('Caisse USD · provisoire'), findsOneWidget);
    expect(
      find.textContaining('2 mouvements de cette tablette'),
      findsOneWidget,
    );
  });
}
