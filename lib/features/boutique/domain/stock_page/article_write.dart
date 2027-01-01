import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_family.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_size.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/pricing_mode.dart';

/// Un article à créer ou à modifier, tel que l'éditeur l'envoie.
class ArticleWrite extends Equatable {
  /// `null` : création.
  final String? id;
  final String academicYearId;

  /// Vide : généré à la création, inchangé à la modification.
  final String code;
  final String label;
  final ArticleFamily family;
  final PricingMode pricingMode;
  final int? unitPriceInCents;
  final Map<String, int> levelPrices;
  final String currency;
  final bool active;
  final bool stockTracked;
  final SizeScheme sizeScheme;
  final int alertThreshold;

  const ArticleWrite({
    this.id,
    required this.academicYearId,
    this.code = '',
    required this.label,
    required this.family,
    required this.pricingMode,
    this.unitPriceInCents,
    this.levelPrices = const {},
    required this.currency,
    this.active = true,
    required this.stockTracked,
    required this.sizeScheme,
    required this.alertThreshold,
  });

  /// La même saisie, sur un article qui existe déjà.
  ArticleWrite withId(String id) => ArticleWrite(
    id: id,
    academicYearId: academicYearId,
    code: code,
    label: label,
    family: family,
    pricingMode: pricingMode,
    unitPriceInCents: unitPriceInCents,
    levelPrices: levelPrices,
    currency: currency,
    active: active,
    stockTracked: stockTracked,
    sizeScheme: sizeScheme,
    alertThreshold: alertThreshold,
  );

  /// L'article tel quel, remis en vente. `null` quand sa famille ou son mode
  /// de prix ne sont pas connus de cette version : les renvoyer les changerait.
  static ArticleWrite? restoring(BoutiqueArticle article) {
    final family = article.family;
    final mode = article.pricingMode;
    if (family == null || mode == null) return null;
    return ArticleWrite(
      id: article.id,
      academicYearId: article.academicYearId,
      code: article.code,
      label: article.label,
      family: family,
      pricingMode: mode,
      unitPriceInCents: article.unitPriceInCents,
      levelPrices: article.levelPrices,
      currency: article.currency,
      stockTracked: article.stockTracked,
      sizeScheme: article.sizeScheme,
      alertThreshold: article.alertThreshold,
    );
  }

  @override
  List<Object?> get props => [
    id,
    academicYearId,
    code,
    label,
    family,
    pricingMode,
    unitPriceInCents,
    levelPrices,
    currency,
    active,
    stockTracked,
    sizeScheme,
    alertThreshold,
  ];
}
