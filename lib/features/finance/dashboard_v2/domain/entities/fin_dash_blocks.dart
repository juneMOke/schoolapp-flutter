import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/money/money.dart';

/// La variation d'une tuile : pourcentage arrondi, et le montant de la
/// période comparée (« vs 2025–2026 à la même date : 26 534 $ »).
/// `percent == null` : rien à comparer.
class FinTrend extends Equatable {
  final int? percent;
  final int? previousInCents;

  const FinTrend({this.percent, this.previousInCents});

  static const FinTrend none = FinTrend();

  @override
  List<Object?> get props => [percent, previousInCents];
}

/// Une caisse en espèces (R1) : ce qui y est entré, en sa devise.
class FinTill extends Equatable {
  final Money amount;
  final int receiptCount;
  final FinTrend trend;

  const FinTill({
    required this.amount,
    required this.receiptCount,
    this.trend = FinTrend.none,
  });

  String get currency => amount.currency;

  @override
  List<Object?> get props => [amount, receiptCount, trend];
}

/// Le compte mobile money, séparé des caisses (PAY-05).
class FinMobileMoney extends Equatable {
  final int count;
  final List<Money> amounts;

  const FinMobileMoney({required this.count, required this.amounts});

  @override
  List<Object?> get props => [count, amounts];
}

/// L'équivalent total « indicatif », seule somme entre devises (A1).
class FinEquivalent extends Equatable {
  final Money amount;
  final num? rate;
  final DateTime? rateEffectiveFrom;

  const FinEquivalent({
    required this.amount,
    this.rate,
    this.rateEffectiveFrom,
  });

  @override
  List<Object?> get props => [amount, rate, rateEffectiveFrom];
}

/// La règle de comparaison du serveur (V4) ; le libellé se compose ici.
enum FinComparisonKind {
  sameDayLastWeek('SAME_DAY_LAST_WEEK'),
  previousWeek('PREVIOUS_WEEK'),
  previousMonth('PREVIOUS_MONTH'),
  sameDateLastYear('SAME_DATE_LAST_YEAR'),
  previousSpan('PREVIOUS_SPAN'),
  unknown(null);

  const FinComparisonKind(this.wire);
  final String? wire;

  static FinComparisonKind fromWire(String? v) {
    for (final k in values) {
      if (k.wire != null && k.wire == v) return k;
    }
    return unknown;
  }
}

class FinComparison extends Equatable {
  final FinComparisonKind kind;
  final DateTime from;
  final DateTime to;

  const FinComparison({
    required this.kind,
    required this.from,
    required this.to,
  });

  @override
  List<Object?> get props => [kind, from, to];
}

/// « À traiter » (R4), dans l'ordre du contrat ; un point à 0 se tait.
class FinToProcess extends Equatable {
  final int withoutReasonCount;
  final List<String> withoutReasonAuthors;
  final int cancelledCount;
  final List<Money> cancelledAmounts;
  final int lateCancellationCount;
  final int refundsDueCount;
  final List<Money> refundsDueAmounts;

  const FinToProcess({
    this.withoutReasonCount = 0,
    this.withoutReasonAuthors = const [],
    this.cancelledCount = 0,
    this.cancelledAmounts = const [],
    this.lateCancellationCount = 0,
    this.refundsDueCount = 0,
    this.refundsDueAmounts = const [],
  });

  bool get isEmpty =>
      withoutReasonCount == 0 &&
      cancelledCount == 0 &&
      lateCancellationCount == 0 &&
      refundsDueCount == 0;

  @override
  List<Object?> get props => [
    withoutReasonCount,
    withoutReasonAuthors,
    cancelledCount,
    cancelledAmounts,
    lateCancellationCount,
    refundsDueCount,
    refundsDueAmounts,
  ];
}

/// Le pas du rythme, choisi par le serveur (au-delà de 45 jours : la semaine).
enum FinRhythmStep { day, week }

/// Une barre du rythme : encaissé au jour de perception, annulé au jour de
/// l'annulation (R3), en centimes de la caisse.
class FinRhythmPoint extends Equatable {
  final DateTime date;
  final int amountInCents;
  final int cancelledInCents;
  final bool current;

  const FinRhythmPoint({
    required this.date,
    required this.amountInCents,
    this.cancelledInCents = 0,
    this.current = false,
  });

  @override
  List<Object?> get props => [date, amountInCents, cancelledInCents, current];
}

class FinRhythmSeries extends Equatable {
  final String currency;
  final List<FinRhythmPoint> points;

  const FinRhythmSeries({required this.currency, required this.points});

  @override
  List<Object?> get props => [currency, points];
}

/// Un frais dans une caisse (R6).
class FinFeeItemShare extends Equatable {
  final String? feeItemId;
  final String? feeCode;
  final String? name;
  final Money amount;
  final int sharePercent;
  final int receiptCount;
  final int studentCount;

  const FinFeeItemShare({
    this.feeItemId,
    this.feeCode,
    this.name,
    required this.amount,
    required this.sharePercent,
    required this.receiptCount,
    required this.studentCount,
  });

  /// La part non ventilée des reçus (avenant C6) : ni frais ni nature. Elle
  /// tient sa ligne pour que la somme des lignes égale la tuile (A2), et se
  /// range toujours en dernier.
  bool get isUnallocated => feeItemId == null && feeCode == null;

  @override
  List<Object?> get props => [
    feeItemId,
    feeCode,
    name,
    amount,
    sharePercent,
    receiptCount,
    studentCount,
  ];
}

/// Les frais réglés d'une devise (R7, V3), tous montants en cette devise.
class FinFeesSettled extends Equatable {
  final String currency;
  final int collectedInCents;
  final int leftForOtherInCents;
  final int settledWithOtherInCents;
  final int settledInCents;

  const FinFeesSettled({
    required this.currency,
    required this.collectedInCents,
    required this.leftForOtherInCents,
    required this.settledWithOtherInCents,
    required this.settledInCents,
  });

  @override
  List<Object?> get props => [
    currency,
    collectedInCents,
    leftForOtherInCents,
    settledWithOtherInCents,
    settledInCents,
  ];
}

/// Le meilleur jour d'une caisse (R8).
class FinBestDay extends Equatable {
  final DateTime date;
  final Money amount;

  const FinBestDay({required this.date, required this.amount});

  @override
  List<Object?> get props => [date, amount];
}

class FinHighlights extends Equatable {
  final List<FinBestDay> bestDays;
  final List<Money> averageReceipt;
  final int? usdSharePercent;
  final int? cashSharePercent;
  final int mobileMoneyCount;

  const FinHighlights({
    this.bestDays = const [],
    this.averageReceipt = const [],
    this.usdSharePercent,
    this.cashSharePercent,
    this.mobileMoneyCount = 0,
  });

  @override
  List<Object?> get props => [
    bestDays,
    averageReceipt,
    usdSharePercent,
    cashSharePercent,
    mobileMoneyCount,
  ];
}
