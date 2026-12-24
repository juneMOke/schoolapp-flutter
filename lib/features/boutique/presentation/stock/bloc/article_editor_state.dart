import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_family.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_size.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/pricing_mode.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/helpers/price_input.dart';

class ArticleEditorRequest {
  /// `null` : nouvel article.
  final BoutiqueArticle? article;
  final String academicYearId;
  final String currency;

  /// Les niveaux de l'école : un prix par niveau les veut tous.
  final List<String> levelIds;

  /// Du stock a déjà été reçu ou compté : suivi et tailles ne changent plus.
  final bool settingsLocked;

  const ArticleEditorRequest({
    this.article,
    required this.academicYearId,
    required this.currency,
    required this.levelIds,
    this.settingsLocked = false,
  });
}

enum ArticleEditorStatus {
  editing,
  saving,
  created,
  updated,
  retired,
  restored,
}

enum ArticleMissing { label, price }

class ArticleEditorState extends Equatable {
  final String label;
  final String code;

  /// `null` : la famille servie n'est pas connue de cette version.
  final ArticleFamily? family;
  final PricingMode pricingMode;
  final String unitPrice;
  final Map<String, String> levelPrices;
  final bool stockTracked;
  final SizeScheme sizeScheme;
  final int alertThreshold;
  final ArticleEditorStatus status;
  final Failure? failure;

  /// Les ventes déjà faites, quand le serveur les a dites.
  final int? saleCount;

  /// Ce qui se saisit, sans l'envoi ni les ventes lues.
  List<Object?> get typed => [
    label,
    code,
    family,
    pricingMode,
    unitPrice,
    {
      for (final MapEntry(:key, :value) in levelPrices.entries)
        if (value.isNotEmpty) key: value,
    }.toString(),
    stockTracked,
    sizeScheme,
    alertThreshold,
  ];

  const ArticleEditorState({
    this.label = '',
    this.code = '',
    this.family = ArticleFamily.uniforme,
    this.pricingMode = PricingMode.prixUnique,
    this.unitPrice = '',
    this.levelPrices = const {},
    this.stockTracked = true,
    this.sizeScheme = SizeScheme.none,
    this.alertThreshold = BoutiqueArticle.defaultAlertThreshold,
    this.status = ArticleEditorStatus.editing,
    this.failure,
    this.saleCount,
  });

  factory ArticleEditorState.of(BoutiqueArticle a) => ArticleEditorState(
    label: a.label,
    code: a.code,
    family: a.family,
    pricingMode: a.pricingMode ?? PricingMode.prixUnique,
    unitPrice: PriceInput.format(a.unitPriceInCents),
    levelPrices: {
      for (final MapEntry(:key, :value) in a.levelPrices.entries)
        key: PriceInput.format(value),
    },
    stockTracked: a.stockTracked,
    sizeScheme: a.sizeScheme,
    alertThreshold: a.alertThreshold,
  );

  bool get done =>
      status != ArticleEditorStatus.editing &&
      status != ArticleEditorStatus.saving;

  ArticleEditorState copyWith({
    String? label,
    String? code,
    ArticleFamily? family,
    PricingMode? pricingMode,
    String? unitPrice,
    Map<String, String>? levelPrices,
    bool? stockTracked,
    SizeScheme? sizeScheme,
    int? alertThreshold,
    ArticleEditorStatus? status,
    Failure? failure,
    int? saleCount,
  }) => ArticleEditorState(
    label: label ?? this.label,
    code: code ?? this.code,
    family: family ?? this.family,
    pricingMode: pricingMode ?? this.pricingMode,
    unitPrice: unitPrice ?? this.unitPrice,
    levelPrices: levelPrices ?? this.levelPrices,
    stockTracked: stockTracked ?? this.stockTracked,
    sizeScheme: sizeScheme ?? this.sizeScheme,
    alertThreshold: alertThreshold ?? this.alertThreshold,
    status: status ?? this.status,
    failure: failure,
    saleCount: saleCount ?? this.saleCount,
  );

  @override
  List<Object?> get props => [
    label,
    code,
    family,
    pricingMode,
    unitPrice,
    levelPrices,
    stockTracked,
    sizeScheme,
    alertThreshold,
    status,
    failure,
    saleCount,
  ];
}
