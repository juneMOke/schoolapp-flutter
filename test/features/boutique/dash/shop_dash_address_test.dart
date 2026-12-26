import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dash_window.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_journal.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_family.dart';
import 'package:school_app_flutter/features/boutique/domain/rules/sale_status.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/helpers/shop_dash_address.dart';

import 'shop_dash_demo.dart';

void main() {
  test('l\'écran par défaut laisse l\'adresse nue', () {
    expect(
      const ShopDashAddress().toParams().values.whereType<String>(),
      isEmpty,
    );
    expect(ShopDashAddress.fromParams(const {}), const ShopDashAddress());
  });

  test('aller-retour de tous les critères', () {
    final address = ShopDashAddress(
      view: ShopDashView.journal,
      window: ShopDashWindow.days(
        ShopPeriod.week,
        DateTime(2026, 9, 1),
        DateTime(2026, 9, 3),
      ),
      filter: ShopJournalFilter(
        status: SaleStatus.toDeliver,
        view: ShopJournalView.student,
        query: 'moke',
        currency: 'CDF',
        family: ArticleFamily.values.first,
        articleId: poloId,
        overdue: true,
      ),
      page: 2,
    );
    expect(ShopDashAddress.fromParams(address.toParams()), address);
  });

  test('une valeur illisible retombe sur le défaut', () {
    final a = ShopDashAddress.fromParams(const {
      'onglet': 'autre',
      'periode': 'siecle',
      'du': '2026-09-05',
      'au': '2026-09-01',
      'devise': 'EUR',
      'article': '1 OR 1',
      'page': '-4',
    });
    expect(a, const ShopDashAddress());
  });

  test(
    '« à remettre » ouvre toutes les années, les chiffres gardent l\'an',
    () {
      final a = const ShopDashAddress().openToDeliver(overdue: true);
      expect(a.window.period, ShopPeriod.all);
      expect(a.dashPeriod, ShopPeriod.year);
      expect(a.filter.overdue, isTrue);
    },
  );
}
