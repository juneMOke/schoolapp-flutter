import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_family.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_size.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_stock.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/pricing_mode.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/stock_level.dart';
import 'package:school_app_flutter/features/boutique/domain/rules/pending_stock.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/stock_movement.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/stock_shelf.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group_bundle.dart';

/// Les données de démonstration de la maquette `bq-stock`.
SchoolLevelGroupBundle _cycle(
  String id,
  String name,
  String code,
  List<(String, String)> levels,
) => SchoolLevelGroupBundle(
  group: SchoolLevelGroup(id: id, name: name, code: code, displayOrder: 0),
  levels: [
    for (final (i, l) in levels.indexed)
      SchoolLevel(
        id: l.$1,
        name: l.$2,
        code: l.$1.toUpperCase(),
        displayOrder: i,
        splitIntoClassrooms: false,
      ),
  ],
);

final demoYear = AcademicYearContext(
  academicYear: AcademicYear(
    id: 'ay-1',
    name: '2026-2027',
    startDate: DateTime(2026, 8, 31),
    endDate: DateTime(2027, 7, 2),
    current: true,
  ),
  schoolLevelGroups: [
    _cycle('pri', 'Primaire', 'PRIMAIRE', [
      ('p5', '5ème primaire'),
      ('p6', '6ème primaire'),
    ]),
    _cycle('sec', 'Secondaire', 'SECONDAIRE', [
      ('s7', '7ème (CTEB)'),
      ('s8', '8ème (CTEB)'),
      ('h1', '1ère humanités'),
      ('h2', '2ème humanités'),
    ]),
  ],
);

const demoLevelIds = ['p5', 'p6', 's7', 's8', 'h1', 'h2'];

BoutiqueArticle article(
  String id,
  String label,
  ArticleFamily family, {
  int? price,
  List<int>? byLevel,
  bool tracked = true,
  SizeScheme sizes = SizeScheme.none,
  int threshold = 3,
  bool active = true,
}) => BoutiqueArticle(
  id: id,
  academicYearId: 'ay-1',
  code: id.toUpperCase(),
  label: label,
  family: family,
  pricingMode: byLevel == null
      ? PricingMode.prixUnique
      : PricingMode.prixParNiveau,
  unitPriceInCents: price,
  levelPrices: {
    if (byLevel != null)
      for (final (i, id) in demoLevelIds.indexed) id: byLevel[i] * 100,
  },
  currency: 'USD',
  productId: 'prod-$id',
  active: active,
  stockTracked: tracked,
  sizeScheme: sizes,
  alertThreshold: threshold,
);

final demoArticles = [
  article(
    'polo',
    'Polo Lacoste',
    ArticleFamily.uniforme,
    byLevel: [10, 10, 10, 10, 15, 15],
    sizes: SizeScheme.age,
  ),
  article(
    'chem',
    'Chemise blanche',
    ArticleFamily.uniforme,
    byLevel: [8, 8, 9, 9, 12, 12],
    sizes: SizeScheme.age,
  ),
  article(
    'ecus',
    'Écusson brodé',
    ArticleFamily.uniforme,
    price: 1000,
    threshold: 10,
  ),
  article(
    'surv',
    'Tenue de sport (survêtement)',
    ArticleFamily.uniforme,
    byLevel: [18, 18, 20, 20, 22, 22],
    sizes: SizeScheme.letter,
  ),
  article(
    'jour',
    'Journal de classe',
    ArticleFamily.fournitures,
    price: 500,
    threshold: 10,
  ),
  article(
    'prom',
    'Ticket de promenade',
    ArticleFamily.activites,
    price: 300,
    tracked: false,
  ),
  article(
    'doss',
    'Retrait de dossier',
    ArticleFamily.actes,
    price: 1500,
    tracked: false,
  ),
  article(
    'dupl',
    'Duplicata de bulletin',
    ArticleFamily.actes,
    price: 400,
    tracked: false,
  ),
];

Map<StockKey, StockLevel> levelsOf(
  String id,
  List<(String?, int, int)> sizes, {
  String? countedAt = '2026-08-03T08:00:00Z',
}) => {
  for (final (size, onHand, reserved) in sizes)
    ('prod-$id', size): StockLevel(
      productId: 'prod-$id',
      size: size,
      onHand: onHand,
      reserved: reserved,
      opened: true,
      countedAt: countedAt,
    ),
};

List<(String?, int, int)> ages(List<int> onHand, {int reservedFirst = 0}) => [
  for (final (i, size) in SizeScheme.age.sizes.indexed)
    (size, onHand[i], i == 0 ? reservedFirst : 0),
];

final demoStock = BoutiqueStock({
  ...levelsOf('polo', ages([0, 1, 11, 6, 15, 13, 4], reservedFirst: 2)),
  ...levelsOf('chem', ages([2, 3, 16, 6, 17, 8, 4])),
  ...levelsOf('ecus', [(null, 26, 0)]),
  ...levelsOf('jour', [(null, 28, 0)]),
  ...levelsOf('surv', [('S', 0, 7), ('M', 12, 0), ('L', 7, 0), ('XL', 7, 0)]),
});

final demoShelf = StockShelf(articles: demoArticles, stock: demoStock);

StockMovement _reception(
  String id,
  DateTime at,
  String articleId,
  String label,
  String supplier,
  int delta, {
  SizeScheme scheme = SizeScheme.none,
  List<(String, int)> sizes = const [],
}) => StockMovement(
  id: id,
  kind: StockMovementKind.reception,
  occurredAt: at,
  articleId: articleId,
  label: label,
  sizeScheme: scheme,
  authorName: 'Mbala Thérèse',
  supplier: supplier,
  delta: delta,
  sizes: [for (final (s, d) in sizes) MovementSize(size: s, delta: d)],
);

final demoMovements = [
  StockMovement(
    id: 'm1',
    kind: StockMovementKind.inventory,
    occurredAt: DateTime.utc(2026, 8, 30, 16),
    articleId: 'jour',
    label: 'Journal de classe',
    authorName: 'Mbala Thérèse',
    reasonCode: 'DAMAGED',
    delta: -2,
    sizes: const [MovementSize(delta: -2, expected: 30, counted: 28)],
  ),
  _reception(
    'm2',
    DateTime.utc(2026, 8, 25, 9),
    'polo',
    'Polo Lacoste',
    'Atelier Couture Gombe',
    24,
    scheme: SizeScheme.age,
    sizes: const [('AGE_4', 6), ('AGE_8', 6), ('AGE_12', 6), ('AGE_16', 6)],
  ),
  _reception(
    'm3',
    DateTime.utc(2026, 8, 25, 8),
    'surv',
    'Tenue de sport (survêtement)',
    'Sport Plus Kinshasa',
    12,
    scheme: SizeScheme.letter,
    sizes: const [('S', 3), ('M', 3), ('L', 3), ('XL', 3)],
  ),
  _reception(
    'm4',
    DateTime.utc(2026, 8, 3, 8),
    'jour',
    'Journal de classe',
    'Librairie Papyrus',
    120,
  ),
  StockMovement(
    id: 'm5',
    kind: StockMovementKind.pricesChanged,
    occurredAt: DateTime.utc(2026, 8, 3, 7),
    articleId: 'polo',
    label: 'Polo Lacoste',
    authorName: 'Mbala Thérèse',
    prices: const [
      MovementPrice(levelId: 'h1', oldInCents: 1400, newInCents: 1500),
    ],
  ),
];

final demoPreviousYear = AcademicYear(
  id: 'ay-0',
  name: '2025-2026',
  startDate: DateTime(2025, 9),
  endDate: DateTime(2026, 7, 2),
  current: false,
);
