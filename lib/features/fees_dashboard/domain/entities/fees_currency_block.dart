import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_trend.dart';

/// Ce qu'une devise **reçue** a perçu de frais sur la fenêtre.
///
/// Tous les montants sont en centimes de [currency], jamais convertis : un
/// bloc ne s'additionne à aucun autre.
class FeesCurrencyBlock extends Equatable {
  final String currency;

  /// Perçu sur la fenêtre comptée.
  final int total;

  /// Paiements distincts ayant alimenté **cette** devise (un paiement mixte
  /// compte une fois dans chacune de ses devises).
  final int receiptCount;

  /// `total ÷ receiptCount` calculé par le serveur ; 0 sans reçu. Lu, jamais
  /// recalculé.
  final int averageTicket;

  final FeesTrend trend;

  /// La série dessinée, jours vides compris (à 0). Sur la journée, elle porte
  /// les 7 derniers jours : son total ne vaut donc **pas** [total].
  final List<FeesBucket> series;

  /// La barre la plus forte de la série dessinée ; `null` si tout vaut 0.
  final FeesBestBucket? bestBucket;

  /// La ventilation par rubrique, en devise **reçue** : Σ amount = [total] au
  /// centime. Montant décroissant ; la part non ventilée vient en dernier.
  final List<FeesFeeCodeShare> byFeeCode;

  const FeesCurrencyBlock({
    required this.currency,
    required this.total,
    required this.receiptCount,
    required this.averageTicket,
    this.trend = FeesTrend.none,
    this.series = const [],
    this.bestBucket,
    this.byFeeCode = const [],
  });

  bool get hasNoReceipts => receiptCount == 0;

  @override
  List<Object?> get props => [
    currency,
    total,
    receiptCount,
    averageTicket,
    trend,
    series,
    bestBucket,
    byFeeCode,
  ];
}

/// Une barre de la série. [key] vaut `AAAA-MM-JJ` (jour, ou premier jour d'une
/// tranche de 7 jours) ou `AAAA-MM` (mois, sur l'année).
class FeesBucket extends Equatable {
  final String key;
  final int total;

  /// La clé d'aujourd'hui — mise en relief.
  final bool current;

  const FeesBucket({
    required this.key,
    required this.total,
    this.current = false,
  });

  @override
  List<Object?> get props => [key, total, current];
}

class FeesBestBucket extends Equatable {
  final String key;
  final int total;

  /// Part de ce qui est **dessiné**, pas du total de la fenêtre.
  final int sharePercent;

  const FeesBestBucket({
    required this.key,
    required this.total,
    required this.sharePercent,
  });

  @override
  List<Object?> get props => [key, total, sharePercent];
}

/// Une rubrique (nature de frais) et ce qu'elle a perçu dans la devise du bloc.
class FeesFeeCodeShare extends Equatable {
  /// `null` = la part **non ventilée** (une ligne sans imputation de son pivot).
  final String? code;

  /// Le titre de section que l'école donne à la nature ; `null` si non ventilé.
  final String? label;

  final int amount;

  /// Entier de lecture seulement : la somme peut valoir 99 ou 101.
  final int sharePercent;

  const FeesFeeCodeShare({
    required this.code,
    required this.label,
    required this.amount,
    required this.sharePercent,
  });

  bool get isUnallocated => code == null;

  @override
  List<Object?> get props => [code, label, amount, sharePercent];
}
