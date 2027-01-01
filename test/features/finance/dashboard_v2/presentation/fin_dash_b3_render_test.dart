import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/data/models/fin_dashboard_model.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_blocks.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/banner/fin_dash_tiles.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/overview/fin_dash_fee_items_panel.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/overview/fin_dash_share_row.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import 'fin_dash_harness.dart';

Widget _app(Widget child) => MaterialApp(
  theme: AppTheme.light,
  locale: const Locale('fr'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

FinFeeItemShare _item(String? id, String? code, String? name, int cents) =>
    FinFeeItemShare(
      feeItemId: id,
      feeCode: code,
      name: name,
      amount: Money(cents, 'USD'),
      sharePercent: 10,
      receiptCount: 1,
      studentCount: 1,
    );

void main() {
  testWidgets('la part non ventilée reste en dernier, libellé de la tablette '
      '(C6)', (tester) async {
    final tapped = <FinFeeItemShare>[];
    await tester.pumpWidget(
      _app(
        FinDashFeeItemsPanel(
          currency: 'USD',
          // Le plus gros montant est le reste : il ne passe pas devant.
          items: [
            _item(null, null, 'unallocated', 900000),
            _item('fi-1', 'TUITION', 'Minerval', 500),
            _item(null, 'TRANSPORT', 'Transport', 300),
          ],
          onItem: tapped.add,
        ),
      ),
    );
    final rows = tester
        .widgetList<FinDashShareRow>(find.byType(FinDashShareRow))
        .toList();
    expect(rows.map((r) => r.label), ['Minerval', 'Transport', 'Non ventilé']);
    expect(rows.last.onTap, isNull);
    expect(rows[1].onTap, isNotNull);
  });

  testWidgets('sans taux : l équivalent dit « — », pas « ≈ 0 \$ » (C4)', (
    tester,
  ) async {
    final json = finFixture('fin_dashboard_response.json')
      ..['equivalent'] = null;
    final d = FinDashboardModel.fromJson(json).toEntity();
    await tester.pumpWidget(
      _app(
        FinDashTiles(
          dashboard: d,
          width: 400,
          onTill: (_) {},
          onMobileMoney: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('—'), findsOneWidget);
    expect(find.textContaining('≈'), findsNothing);
  });
}
