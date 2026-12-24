import 'package:school_app_flutter/features/boutique/data/local/boutique_local_models.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_size.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/pricing_mode.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/article_sheet.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/article_write.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/catalog_carry_over.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/price_change.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/stock_movement.dart';

/// Les formes du fil de la page Articles et stock (contrat Boutique v2 §4).
/// Un champ obligatoire manquant lève : la garde en ligne en fait une panne
/// serveur, jamais un écran à moitié vrai.
abstract final class BoutiqueStockPageWire {
  static Map<String, dynamic> _map(Object? raw) => raw is Map<String, dynamic>
      ? raw
      : throw const FormatException('Réponse boutique illisible.');

  static List<Map<String, dynamic>> maps(Object? raw) => [
    for (final item in raw as List? ?? const []) _map(item),
  ];

  static int? _int(Object? raw) => (raw as num?)?.toInt();

  static BoutiqueArticleLocalModel article(Object? raw) {
    final json = _map(raw);
    return BoutiqueArticleLocalModel(
      id: json['id'] as String,
      academicYearId: json['academicYearId'] as String,
      code: json['code'] as String,
      label: json['label'] as String,
      family: json['family'] as String,
      pricingMode: json['pricingMode'] as String,
      unitPriceInCents: _int(json['unitPriceInCents']),
      levelPrices: {
        for (final cell in maps(json['levelPrices']))
          cell['schoolLevelId'] as String: _int(cell['priceInCents'])!,
      },
      currency: json['currency'] as String,
      productId: json['productId'] as String?,
      active: json['active'] != false,
      stockTracked: json['stockTracked'] == true,
      sizeScheme: json['sizeScheme'] as String?,
      alertThreshold:
          _int(json['alertThreshold']) ?? BoutiqueArticle.defaultAlertThreshold,
    );
  }

  static List<BoutiqueArticleLocalModel> articles(Object? raw) => [
    for (final item in maps(raw)) article(item),
  ];

  static Map<String, dynamic> write(ArticleWrite a) => {
    'academicYearId': a.academicYearId,
    if (a.code.trim().isNotEmpty) 'code': a.code.trim(),
    'label': a.label.trim(),
    'family': a.family.wire,
    'pricingMode': a.pricingMode.wire,
    if (a.pricingMode == PricingMode.prixUnique)
      'unitPriceInCents': a.unitPriceInCents
    else
      'levelPrices': [
        for (final MapEntry(:key, :value) in a.levelPrices.entries)
          {'schoolLevelId': key, 'priceInCents': value},
      ],
    'currency': a.currency,
    'active': a.active,
    'stockTracked': a.stockTracked,
    'sizeScheme': a.sizeScheme.wire,
    'alertThreshold': a.alertThreshold,
  };

  static Map<String, dynamic> change(PriceChange c) => {
    'articleId': c.cell.$1,
    'schoolLevelId': c.cell.$2,
    'expectedPriceInCents': c.expectedInCents,
    'priceInCents': c.priceInCents,
  };

  static Map<PriceCell, int?> staleCells(Map<String, dynamic>? details) => {
    for (final cell in maps(details?['cells']))
      (cell['articleId'] as String, cell['schoolLevelId'] as String?): _int(
        cell['currentPriceInCents'],
      ),
  };

  static CatalogCarryOver carryOver(Map<String, dynamic> json) =>
      CatalogCarryOver(
        copied: maps(json['copied']).length,
        skipped: [
          for (final s in maps(json['skipped']))
            (s['code'] as String? ?? '', CarrySkipReason.fromWire(s['reason'])),
        ],
        missingPrices: maps(json['unmatchedLevels']).length,
      );

  static ArticleSheet sheet(Object? raw) {
    final json = _map(raw);
    return ArticleSheet(
      received: {
        for (final s in maps(json['sizes']))
          s['size'] as String?: _int(s['received']) ?? 0,
      },
      soldUnits: _int(json['soldUnits']) ?? 0,
      saleCount: _int(json['saleCount']) ?? 0,
    );
  }

  static StockMovementPage movements(Object? raw) {
    final json = _map(raw);
    return StockMovementPage(
      total: _int(json['totalElements']) ?? 0,
      page: _int(json['page']) ?? 0,
      items: [for (final item in maps(json['items'])) _movement(item)],
    );
  }

  static StockMovement _movement(Map<String, dynamic> j) => StockMovement(
    id: j['id'] as String,
    kind: StockMovementKind.fromWire(j['kind']),
    occurredAt: DateTime.parse(j['occurredAt'] as String),
    articleId: j['articleId'] as String? ?? '',
    label: j['label'] as String? ?? '',
    sizeScheme: SizeScheme.fromWire(j['sizeScheme'] as String?),
    authorName: j['authorName'] as String?,
    supplier: j['supplier'] as String?,
    reasonCode: j['reasonCode'] as String?,
    delta: _int(j['delta']),
    sizes: [
      for (final s in maps(j['sizes']))
        MovementSize(
          size: s['size'] as String?,
          delta: _int(s['delta']),
          expected: _int(s['expected']),
          counted: _int(s['counted']),
        ),
    ],
    prices: [
      for (final p in maps(j['priceChanges']))
        MovementPrice(
          levelId: p['schoolLevelId'] as String?,
          oldInCents: _int(p['oldPriceInCents']),
          newInCents: _int(p['newPriceInCents']),
        ),
    ],
    anomaly: j['anomaly'] as String?,
  );
}
