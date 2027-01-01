import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dash_window.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dashboard.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_family.dart';

typedef Json = Map<String, dynamic>;

/// Les lectures communes du fil. Une clé inconnue s'ignore ; un chiffre qui
/// manque lève : un tableau à zéro ferait croire que rien n'a été vendu.
abstract final class ShopWire {
  static List<Json> objects(Object? raw) => [
    for (final item in raw is List ? raw : const [])
      if (item is Json) item,
  ];

  static int count(Json json, String key) => (json[key] as num).toInt();

  static String? text(Object? raw) {
    final text = raw is String ? raw.trim() : '';
    return text.isEmpty ? null : text;
  }

  static DateTime day(Object? raw) {
    final d = DateTime.parse(raw as String);
    return DateTime(d.year, d.month, d.day);
  }

  static DateTime? dayOrNull(Object? raw) => raw == null ? null : day(raw);

  static DateTime instant(Object? raw) => DateTime.parse(raw as String).toUtc();

  static List<Money> amounts(Object? raw) => [
    for (final m in objects(raw))
      Money.parse(count(m, 'amountInCents'), m['currency'] as String),
  ];
}

/// `GET /boutique/v2/dashboard` (contrat §4).
abstract final class ShopDashboardWire {
  static ShopDashboard parse(Json json) {
    final tiles = json['tiles'] as Json;
    final toDeliver = tiles['toDeliver'] as Json;
    final alerts = tiles['stockAlerts'] as Json;
    final todo = json['todo'] as Json;
    final out = todo['outOfStock'] as Json;
    final cancelled = todo['cancelledSales'] as Json;
    return ShopDashboard(
      situationAt: ShopWire.instant(json['situationAt']),
      period: ShopPeriod.fromWire(json['period']) ?? ShopPeriod.month,
      from: ShopWire.day(json['from']),
      to: ShopWire.day(json['to']),
      comparedFrom: ShopWire.dayOrNull(json['comparedFrom']),
      comparedTo: ShopWire.dayOrNull(json['comparedTo']),
      tiles: ShopTiles(
        revenue: ShopWire.amounts(tiles['revenue']),
        saleCount: ShopWire.count(tiles, 'saleCount'),
        articleCount: ShopWire.count(tiles, 'articleCount'),
        studentCount: ShopWire.count(tiles, 'studentCount'),
        toDeliverArticles: ShopWire.count(toDeliver, 'articleCount'),
        toDeliverSales: ShopWire.count(toDeliver, 'saleCount'),
        outOfStock: ShopWire.count(alerts, 'outOfStock'),
        lowStock: ShopWire.count(alerts, 'low'),
      ),
      todo: ShopTodo(
        overdueDeliveries: ShopWire.count(todo, 'overdueDeliveries'),
        outOfStockCount: ShopWire.count(out, 'count'),
        outOfStockItems: [
          for (final item in ShopWire.objects(out['items']))
            (label: item['label'] as String, size: ShopWire.text(item['size'])),
        ],
        cancelledCount: ShopWire.count(cancelled, 'count'),
        cancelledReasonCodes: [
          for (final code in cancelled['reasonCodes'] as List? ?? const [])
            if (code is String) code,
        ],
        inventoryGaps: ShopWire.count(todo, 'inventoryGaps'),
        anomalies: ShopWire.count(todo, 'anomalies'),
      ),
      rhythm: [for (final r in ShopWire.objects(json['rhythm'])) _rhythm(r)],
      families: [
        for (final f in ShopWire.objects(json['families']))
          if (ArticleFamily.fromWire(f['family']) case final family?)
            (family: family, quantity: ShopWire.count(f, 'quantity')),
      ],
      topArticles: [
        for (final a in ShopWire.objects(json['topArticles']))
          ShopTopArticle(
            articleId: a['articleId'] as String,
            label: a['label'] as String,
            family: ArticleFamily.fromWire(a['family']),
            quantity: ShopWire.count(a, 'quantity'),
          ),
      ],
      sizes: [
        for (final s in ShopWire.objects(json['sizes']))
          (size: s['size'] as String, quantity: ShopWire.count(s, 'quantity')),
      ],
    );
  }

  static ShopRhythm _rhythm(Json r) => ShopRhythm(
    currency: Money.parse(0, r['currency'] as String).currency,
    totalInCents: ShopWire.count(r, 'totalInCents'),
    previousInCents: (r['previousInCents'] as num?)?.toInt() ?? 0,
    weekly: r['granularity'] == 'WEEK',
    bars: [
      for (final b in ShopWire.objects(r['buckets']))
        ShopBar(
          from: ShopWire.day(b['from']),
          to: ShopWire.day(b['to']),
          amountInCents: ShopWire.count(b, 'amountInCents'),
          cancelledInCents: ShopWire.count(b, 'cancelledInCents'),
        ),
    ],
  );
}
