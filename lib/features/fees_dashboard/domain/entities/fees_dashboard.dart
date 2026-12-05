import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/entities/stats_context.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_currency_block.dart';

export 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_currency_block.dart';
export 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_trend.dart';

/// Ce que les frais scolaires ont fait **entrer**, sur la fenêtre, en devise
/// **reçue** — jamais la boutique, jamais une conversion.
///
/// Un frais de 10 $ réglé par 23 000 FC pèse 23 000 FC dans le bloc CDF et
/// rien dans le bloc USD : ce que ce paiement a soldé dans la devise du frais
/// est la question du Recouvrement, pas de cet écran.
///
/// Le périmètre est l'école, **toutes années scolaires confondues** : un
/// arriéré N-1 payé aujourd'hui compte aujourd'hui. La lecture du tiroir
/// (`/finance-stats/till`, Trésorerie) filtre l'année courante et peut donc
/// donner un autre chiffre pour la même journée ; c'est voulu.
class FeesDashboard extends Equatable {
  /// Fenêtre comptée (`periodStart`/`periodEnd`) **telle que le serveur l'a
  /// bornée** — jamais recalculée sur la tablette.
  final StatsContext context;

  /// Le fuseau des journées (`Africa/Kinshasa`). Vide s'il n'est pas envoyé.
  final String zone;

  /// Le grain de la série : `day`, `week` ou `month` — annoncé par le serveur,
  /// jamais déduit de la période.
  final String granularity;

  /// Paiements **distincts** de la fenêtre, toutes devises : un paiement payé
  /// en $ et en FC compte une fois. Ce n'est donc pas la somme des
  /// [FeesCurrencyBlock.receiptCount], qui le comptent dans chaque devise.
  /// Seul agrégat inter-devises légitime de l'écran : c'est un compteur.
  final int receiptCount;

  /// Un bloc par devise reçue ou tarifée, à zéro plutôt qu'absent.
  final List<FeesCurrencyBlock> currencies;

  const FeesDashboard({
    required this.context,
    required this.zone,
    required this.granularity,
    required this.receiptCount,
    required this.currencies,
  });

  /// Rien n'est entré sur la fenêtre, dans aucune devise.
  bool get isEmpty => currencies.every((block) => block.hasNoReceipts);

  @override
  List<Object?> get props => [
    context,
    zone,
    granularity,
    receiptCount,
    currencies,
  ];
}
