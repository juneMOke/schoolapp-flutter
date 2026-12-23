import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/decimal_rate.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';

/// Une ligne de **perçu** : ce qui est entré dans le tiroir, dans son unité.
///
/// Complémentaire de [TicketAllocationLine], et dans l'autre devise. Une
/// imputation éteint une créance, donc elle est en devise de créance ; un
/// tender décrit une pile de billets, donc il est en devise reçue. [rateMicros]
/// est le seul nombre qui relie les deux, et il est **gelé** au versement.
class TicketTenderLine extends Equatable {
  /// Le net conservé, jamais le montant présenté.
  final int amountInCents;

  /// La devise reçue.
  final String currency;

  /// Le taux appliqué, en micro-unités. `1 000 000` = perçu et imputé dans la
  /// même unité, ce qui est le cas courant et tout l'historique.
  final int rateMicros;

  /// La devise de la créance contre laquelle ce taux s'applique.
  final String pivotCurrency;

  /// Le taux exact (v208) quand six décimales ne le tiennent pas : le taux
  /// **inverse** d'un frais en francs réglé en dollars (avenant A2), que
  /// [rateMicros] arrondit à `0.000351`. `null` sinon.
  final String? rateText;

  /// L'arrondi déclaré au guichet v2, **en centimes de francs** (avenant A1) :
  /// la devise reçue d'un frais en dollars réglé en francs, le pivot d'un
  /// frais en francs réglé en dollars. 0 sans arrondi.
  final int roundingInCents;

  const TicketTenderLine({
    required this.amountInCents,
    required this.currency,
    this.rateMicros = ExchangeRate.scale,
    required this.pivotCurrency,
    this.rateText,
    this.roundingInCents = 0,
  });

  /// Le taux qui fait foi : [rateText] s'il est lisible, [rateMicros] sinon.
  DecimalRate get exactRate =>
      DecimalRate.tryParse(rateText) ?? DecimalRate.fromMicros(rateMicros);

  /// L'arrondi, quand il est dans la devise **reçue** (frais en dollars réglé
  /// en francs) ; 0 sinon.
  int get roundingInReceived =>
      _isFranc(currency) && !_isFranc(pivotCurrency) ? roundingInCents : 0;

  /// L'arrondi, quand il est dans la devise du **pivot** (frais en francs
  /// réglé en dollars) ; 0 sinon.
  int get roundingInPivot =>
      _isFranc(pivotCurrency) && !_isFranc(currency) ? roundingInCents : 0;

  static bool _isFranc(String code) =>
      CurrencyCode.normalize(code) == CurrencyCode.cdf;

  /// Les lignes de perçu d'un versement réglé **dans la devise de la créance** :
  /// une par devise, taux 1.
  ///
  /// C'est le cas courant, et tout l'historique d'avant la V2 — la forme que le
  /// backfill de la v41 écrit en base. Elle ne coûte aucune arithmétique et
  /// n'imprime aucun taux.
  static List<TicketTenderLine> identityFrom(MoneyBag bag) => [
    for (final amount in bag.entries)
      TicketTenderLine(
        amountInCents: amount.amountInCents,
        currency: amount.currency,
        pivotCurrency: amount.currency,
      ),
  ];

  /// Vrai quand cette ligne ne fait que redire l'imputation — le ticket
  /// n'imprime alors **aucun taux** : un « 1,00 » sur un papier de guichet ferait
  /// chercher au parent ce qui a été converti.
  bool get isIdentity =>
      rateMicros == ExchangeRate.scale && currency == pivotCurrency;

  ExchangeRate get rate => ExchangeRate.parse(
    base: pivotCurrency,
    quote: currency,
    rateMicros: rateMicros,
    effectiveFrom: DateTime.utc(1970),
  );

  Money get amount => Money.parse(amountInCents, currency);

  @override
  List<Object?> get props => [
    amountInCents,
    currency,
    rateMicros,
    pivotCurrency,
    rateText,
    roundingInCents,
  ];
}

/// Une ligne de répartition du versement (zone Z5).
class TicketAllocationLine extends Equatable {
  final String label;
  final int amountInCents;

  /// La devise de CETTE imputation : elle solde une créance, donc elle en tient
  /// exactement une. Scalaire, définitivement.
  final String currency;

  const TicketAllocationLine({
    required this.label,
    required this.amountInCents,
    required this.currency,
  });

  @override
  List<Object?> get props => [label, amountInCents, currency];
}

/// Un versement **antérieur** de l'élève, tel que le pied du ticket le rappelle.
///
/// Ce n'est ni une imputation ni un perçu de CE versement : c'est un fait
/// d'historique, et il ne porte donc que ce qui se relit — la date, et ce qui
/// est entré dans le tiroir ce jour-là.
///
/// [received] est un sac, jamais un scalaire, pour la même raison que le
/// montant reçu du ticket : un passage au guichet peut avoir mêlé des francs et
/// des dollars, et les additionner imprimerait un chiffre qui n'est l'argent de
/// personne.
///
/// ⚠️ **Le perçu, pas l'imputé.** L'historique se lit sous « Montant reçu » et
/// se recompte avec lui ; l'alimenter depuis les imputations ferait diverger
/// deux colonnes de la même pièce dès qu'un franc règle un dollar.
class TicketHistoryEntry extends Equatable {
  /// La date du versement, **déjà en heure locale**. Le gabarit n'en imprime
  /// que le jour : l'heure d'un versement ancien n'aide personne à le
  /// reconnaître, et elle coûterait une colonne au montant.
  final DateTime paidAt;

  /// Ce qui est entré dans le tiroir ce jour-là, par devise reçue.
  final MoneyBag received;

  const TicketHistoryEntry({required this.paidAt, required this.received});

  @override
  List<Object?> get props => [paidAt, received];
}
