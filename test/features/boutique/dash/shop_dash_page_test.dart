import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/sale_cancel_failure.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dash_window.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_journal.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_sale_sheet.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/dashboard/provisional_sale_line.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/dashboard/provisional_sales.dart';
import 'package:school_app_flutter/features/boutique/domain/rules/sale_status.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/sale/shop_anomalies_popin.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/sale/shop_sale_popin.dart';

import 'shop_dash_demo.dart';
import 'shop_dash_harness.dart';

void main() {
  late ShopDashHarness h;
  setUp(() => h = ShopDashHarness());
  tearDown(() => h.dispose());

  Future<void> openJournal(WidgetTester t) =>
      tapOn(t, find.textContaining('Journal'));
  Future<void> openSheet(WidgetTester t) async {
    await openJournal(t);
    await tapOn(t, find.text('KABEYA Marie'));
    expect(find.byType(ShopSalePopin), findsOneWidget);
  }

  ShopJournalFilter lastFilter() => h.repo.questions.last.$2;

  testWidgets('la page demande l\'année, puis les chiffres du mois', (t) async {
    await h.pump(t);
    expect(h.repo.periods, [ShopPeriod.month]);
    expect(h.repo.questions, isEmpty);
    expect(find.text('212'), findsOneWidget);
    expect(find.text('mar 1'), findsWidgets);
  });

  testWidgets('« À remettre » ouvre la liste, toutes années', (t) async {
    await h.pump(t);
    await tapOn(t, find.text('À remettre'));
    expect(h.repo.questions.last.$1.period, ShopPeriod.all);
    expect(lastFilter().status, SaleStatus.toDeliver);
  });

  testWidgets('une famille, un article : le journal filtré', (t) async {
    await h.pump(t);
    await tapOn(t, find.text('Polo Lacoste'));
    expect(lastFilter().articleId, poloId);
  });

  testWidgets('changer la période relit les chiffres', (t) async {
    await h.pump(t);
    await tapOn(t, find.text('Cette semaine'));
    expect(h.repo.periods.last, ShopPeriod.week);
  });

  testWidgets('la recherche part au serveur une fois posée', (t) async {
    await h.pump(t);
    await openJournal(t);
    await t.enterText(find.byType(EditableText).first, 'moke');
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    expect(lastFilter().query, 'moke');
    expect(h.repo.questions.last.$3, 0);
  });

  testWidgets('remettre : écrit en file, puis tout se relit', (t) async {
    await h.pump(t);
    await openSheet(t);
    final before = h.repo.periods.length;
    await tapOn(t, find.text('Remettre'));
    verify(
      () => h.stock.deliver(
        saleId: saleId,
        quantities: {'L1': 1},
        authorName: any(named: 'authorName'),
        served: any(named: 'served'),
      ),
    ).called(1);
    expect(find.byType(ShopSalePopin), findsOneWidget);
    expect(find.text('Remettre'), findsNothing);
    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle();
    await tapOn(t, find.byTooltip('Fermer'));
    expect(find.byType(ShopSalePopin), findsNothing);
    expect(h.repo.periods.length, before + 1);
  });

  testWidgets('annuler exige un motif, puis ferme et relit', (t) async {
    await h.pump(t);
    await openSheet(t);
    await tapOn(t, find.text('Annuler la vente'));
    expect(h.repo.cancels, isEmpty);
    await tapOn(t, find.text('Erreur d’article'));
    await tapOn(t, find.textContaining('Confirmer'));
    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle();
    expect(h.repo.cancels.single.$1, saleId);
    expect(h.repo.cancels.single.$2, SaleCancelReason.wrongArticle);
    expect(find.byType(ShopSalePopin), findsNothing);
    expect(h.repo.periods.length, 2);
  });

  testWidgets('la monnaie rendue : au journal, et à reprendre si on annule', (
    t,
  ) async {
    h.repo.sheetWire = {
      ...saleWire(),
      'collected': [usd(200)],
      'tenders': [
        {...usd(200), 'pivotCurrency': 'CDF', 'rate': 0.000350877193},
      ],
      'changeGiven': [cdf(50000)],
    };
    await h.pump(t);
    await openJournal(t);
    expect(find.text('Rendu 500\u00a0FC'), findsOneWidget);
    await openSheet(t);
    expect(find.text('500\u00a0FC'), findsOneWidget);
    await tapOn(t, find.text('Annuler la vente'));
    expect(
      find.textContaining('la monnaie rendue : 500\u00a0FC'),
      findsOneWidget,
    );
    expect(t.takeException(), isNull);
  });

  testWidgets('annulation refusée : la fiche reste et dit pourquoi', (t) async {
    h.repo.cancelFailure = SaleCancelFailure(SaleCancelRefusal.cashDayClosed);
    await h.pump(t);
    await openSheet(t);
    await tapOn(t, find.text('Annuler la vente'));
    await tapOn(t, find.text('Erreur d’article'));
    await tapOn(t, find.textContaining('Confirmer'));
    expect(find.byType(ShopSalePopin), findsOneWidget);
    expect(find.textContaining('caisse'), findsWidgets);
  });

  testWidgets('la caisse n\'annule pas', (t) async {
    await h.pump(t, perms: cashierPerms);
    await openSheet(t);
    expect(find.text('Annuler la vente'), findsNothing);
    expect(find.textContaining('Seule la Direction'), findsOneWidget);
    expect(find.text('Remettre'), findsOneWidget);
  });

  testWidgets('une anomalie de vente ouvre sa fiche', (t) async {
    await h.pump(t);
    await tapOn(t, find.textContaining('anomalies à vérifier'));
    expect(find.byType(ShopAnomaliesPopin), findsOneWidget);
    await tapOn(t, find.textContaining('Polo Lacoste').last);
    expect(find.byType(ShopSalePopin), findsOneWidget);
  });

  testWidgets('hors ligne : la photo est datée', (t) async {
    h.repo.fromCache = true;
    await h.pump(t, online: false);
    expect(find.textContaining('05/09/2026'), findsOneWidget);
    expect(find.text('212'), findsOneWidget);
  });

  testWidgets('les ventes pas encore parties se disent', (t) async {
    h.unsent(
      ProvisionalSales([
        ProvisionalSaleLine(
          saleId: 'v',
          soldAt: DateTime.utc(2026, 9, 5),
          quantity: 1,
          lineTotal: 1500,
          currency: 'USD',
          family: null,
        ),
      ]),
    );
    await h.pump(t);
    expect(find.textContaining(RegExp(r'1 vente.*15\s\$')), findsOneWidget);
  });

  testWidgets('un refus de droits ne propose pas de réessayer', (t) async {
    h.repo.failure = const UnauthorizedFailure('non');
    await h.pump(t);
    expect(find.text('Réessayer'), findsNothing);
  });

  const formats = <String, Size>{
    '360 téléphone': Size(360, 740),
    '740 téléphone couché': Size(740, 360),
    '600 7″ portrait': Size(600, 960),
    '960 7″ paysage': Size(960, 600),
    '1280 10″ paysage': Size(1280, 800),
    '1440 poste': Size(1440, 900),
    '1920 poste': Size(1920, 1080),
  };

  Future<void> tour(WidgetTester t, Size window, {double scale = 1}) async {
    await h.pump(t, window: window, textScale: scale);
    expect(t.takeException(), isNull, reason: 'vue');
    await tapOn(t, find.textContaining('anomalies à vérifier'));
    expect(t.takeException(), isNull, reason: 'anomalies');
    Navigator.of(t.element(find.byType(ShopAnomaliesPopin))).pop();
    await t.pumpAndSettle();
    await openSheet(t);
    expect(t.takeException(), isNull, reason: 'fiche');
    await tapOn(t, find.text('Annuler la vente'));
    expect(t.takeException(), isNull, reason: 'annulation');
    Navigator.of(t.element(find.byType(ShopSalePopin))).pop();
    await t.pumpAndSettle();
    await tapOn(t, find.text('Par élève'));
    expect(find.text('MOKE Junior'), findsOneWidget);
    expect(t.takeException(), isNull, reason: 'par élève');
  }

  for (final e in formats.entries) {
    testWidgets('${e.key} : rien ne déborde', (t) => tour(t, e.value));
  }
  for (final w in const [Size(360, 740), Size(1280, 800)]) {
    testWidgets('${w.width} à ×1,3', (t) => tour(t, w, scale: 1.3));
  }

  testWidgets('avec le mouvement, la page se pose', (t) async {
    await h.pump(t, motion: true);
    await openJournal(t);
    expect(t.takeException(), isNull);
    expect(find.text('KABEYA Marie'), findsOneWidget);
  });
}
