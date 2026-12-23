import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_blocks.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_window.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_line.dart';

/// Finances ▸ Tableau de bord, tel que le serveur l'a calculé pour une
/// période (contrat §3.2). L'école entière : les filtres du journal ne s'y
/// appliquent pas.
class FinDashboard extends Equatable {
  /// L'année scolaire courante, « 2026-2027 ».
  final String schoolYear;
  final FinDashPeriod period;
  final DateTime periodStart;
  final DateTime periodEnd;
  final DateTime generatedAt;

  /// Les caisses en espèces, USD puis CDF, toujours présentes.
  final List<FinTill> tills;
  final FinMobileMoney mobileMoney;
  final FinEquivalent? equivalent;

  /// `null` : rien à comparer.
  final FinComparison? comparison;
  final FinToProcess toProcess;
  final FinRhythmStep step;
  final List<FinRhythmSeries> rhythm;

  /// Par caisse : les frais qu'elle a réglés, montant décroissant.
  final Map<String, List<FinFeeItemShare>> byFeeItem;
  final List<FinFeesSettled> feesSettled;
  final FinHighlights highlights;
  final List<FinJournalLine> latest;

  /// Le nombre de lignes du journal de la période (compteur de l'onglet).
  final int? journalCount;

  /// Lu sur la dernière photo de l'appareil, hors ligne.
  final bool fromCache;

  const FinDashboard({
    required this.schoolYear,
    required this.period,
    required this.periodStart,
    required this.periodEnd,
    required this.generatedAt,
    required this.tills,
    required this.mobileMoney,
    this.equivalent,
    this.comparison,
    this.toProcess = const FinToProcess(),
    this.step = FinRhythmStep.day,
    this.rhythm = const [],
    this.byFeeItem = const {},
    this.feesSettled = const [],
    this.highlights = const FinHighlights(),
    this.latest = const [],
    this.journalCount,
    this.fromCache = false,
  });

  /// La caisse d'une devise, à zéro si le serveur ne l'a pas rendue (R1).
  FinTill till(String currency) => tills.firstWhere(
    (t) => t.currency == currency,
    orElse: () => FinTill(amount: Money(0, currency), receiptCount: 0),
  );

  /// Aucun reçu sur la période, ni en caisse ni en mobile money, et rien à
  /// traiter : un seul reçu, annulé sans motif, doit encore se voir.
  bool get isEmpty =>
      tills.every((t) => t.receiptCount == 0) &&
      mobileMoney.count == 0 &&
      toProcess.isEmpty &&
      (journalCount ?? 0) == 0;

  FinRhythmSeries? seriesOf(String currency) {
    for (final s in rhythm) {
      if (s.currency == currency) return s;
    }
    return null;
  }

  FinDashboard cached() => FinDashboard(
    schoolYear: schoolYear,
    period: period,
    periodStart: periodStart,
    periodEnd: periodEnd,
    generatedAt: generatedAt,
    tills: tills,
    mobileMoney: mobileMoney,
    equivalent: equivalent,
    comparison: comparison,
    toProcess: toProcess,
    step: step,
    rhythm: rhythm,
    byFeeItem: byFeeItem,
    feesSettled: feesSettled,
    highlights: highlights,
    latest: latest,
    journalCount: journalCount,
    fromCache: true,
  );

  @override
  List<Object?> get props => [
    schoolYear,
    period,
    periodStart,
    periodEnd,
    generatedAt,
    tills,
    mobileMoney,
    equivalent,
    comparison,
    toProcess,
    step,
    rhythm,
    byFeeItem,
    feesSettled,
    highlights,
    latest,
    journalCount,
    fromCache,
  ];
}
