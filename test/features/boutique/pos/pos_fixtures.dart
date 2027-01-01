import 'package:school_app_flutter/features/boutique/domain/entities/article_family.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_size.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/cart_line.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/pricing_mode.dart';

BoutiqueArticle posArticle(
  String id,
  String label,
  ArticleFamily family, {
  int? price,
  Map<String, int> levels = const {},
  SizeScheme sizes = SizeScheme.none,
  bool tracked = false,
}) => BoutiqueArticle(
  id: id,
  academicYearId: 'ay-1',
  code: id.toUpperCase(),
  label: label,
  family: family,
  pricingMode: price == null
      ? PricingMode.prixParNiveau
      : PricingMode.prixUnique,
  unitPriceInCents: price,
  levelPrices: levels,
  currency: 'USD',
  productId: 'prod-$id',
  stockTracked: tracked,
  sizeScheme: sizes,
);

final poloArticle = posArticle(
  'polo',
  'Polo Lacoste',
  ArticleFamily.uniforme,
  levels: const {'lvl-6': 1000, 'lvl-7': 1500},
  sizes: SizeScheme.age,
  tracked: true,
);

final journalArticle = posArticle(
  'journal',
  'Journal de classe',
  ArticleFamily.fournitures,
  price: 500,
  tracked: true,
);

/// Le catalogue de la maquette.
final posArticles = [
  poloArticle,
  posArticle(
    'chemise',
    'Chemise blanche',
    ArticleFamily.uniforme,
    levels: const {'lvl-6': 800, 'lvl-7': 1200},
    sizes: SizeScheme.age,
    tracked: true,
  ),
  posArticle('ecusson', 'Écusson brodé', ArticleFamily.uniforme, price: 1000),
  journalArticle,
  posArticle(
    'promenade',
    'Ticket de promenade',
    ArticleFamily.activites,
    price: 300,
  ),
  posArticle('dossier', 'Retrait de dossier', ArticleFamily.actes, price: 1500),
];

const danielStudent = CartBeneficiary(
  studentId: 'elv-1',
  fullName: 'KABONGO MWAMBA Daniel',
  schoolLevelId: 'lvl-6',
  classroomLabel: '6e A',
);
