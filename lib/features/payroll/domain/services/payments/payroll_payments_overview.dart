import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/helpers/search_normalization_helper.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_entry.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_history.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_ledger.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payments_question.dart';

/// Une tuile du bandeau : un nombre et des montants par devise.
class PayrollPaymentsTally extends Equatable {
  final int count;
  final Map<String, int> amounts;

  const PayrollPaymentsTally(this.count, this.amounts);

  static PayrollPaymentsTally of(
    Iterable<PayrollPaymentEntry> entries,
    int Function(PayrollPaymentEntry entry) amount,
  ) => PayrollPaymentsTally(
    entries.length,
    PayrollPaymentsOverview.sum([
      for (final entry in entries) (entry.currency, amount(entry)),
    ]),
  );

  @override
  List<Object?> get props => [count, amounts];
}

/// Ce qu'un agent a reçu sur la période, dans une devise.
class PayrollReceivedByAgent extends Equatable {
  final String staffMemberId;
  final String currency;
  final int salariesInCents;
  final int arrearsInCents;

  /// Les paiements reçus, du plus récent au plus ancien, avec leur montant.
  final List<(PayrollPaymentEntry, int)> payments;

  const PayrollReceivedByAgent({
    required this.staffMemberId,
    required this.currency,
    required this.salariesInCents,
    required this.arrearsInCents,
    required this.payments,
  });

  int get totalInCents => salariesInCents + arrearsInCents;

  @override
  List<Object?> get props => [
    staffMemberId,
    currency,
    salariesInCents,
    arrearsInCents,
    payments,
  ];
}

/// L'écran Paiements, composé en une fois sur ce que la tablette sait. Les
/// montants restent par devise, jamais additionnés entre elles.
class PayrollPaymentsOverview {
  /// Tout, du plus récent au plus ancien, sans filtre.
  final List<PayrollPaymentEntry> entries;

  const PayrollPaymentsOverview(this.entries);

  static const PayrollPaymentsOverview empty = PayrollPaymentsOverview([]);

  factory PayrollPaymentsOverview.of(PayrollPaymentLedger ledger) {
    final ranks = <String, int>{};
    final entries = [
      for (final group in PayrollPaymentHistory.of(
        ledger.snapshot.disbursements,
      ))
        PayrollPaymentEntry.ofHistory(
          group,
          ledger,
          rank: ranks.update(
            '${group.month}|${group.currency}',
            (rank) => rank + 1,
            ifAbsent: () => 1,
          ),
        ),
      for (final payment in ledger.book.payments)
        if (!payment.isDeleted) PayrollPaymentEntry.of(payment, ledger),
    ];
    entries.sort((a, b) {
      final byDay = b.day.compareTo(a.day);
      if (byDay != 0) return byDay;
      final byMonth = (b.month ?? '').compareTo(a.month ?? '');
      if (byMonth != 0) return byMonth;
      final byRank = (b.trancheRank ?? 99).compareTo(a.trancheRank ?? 99);
      return byRank != 0 ? byRank : b.id.compareTo(a.id);
    });
    return PayrollPaymentsOverview(entries);
  }

  PayrollPaymentEntry? entry(String? id) {
    if (id == null) return null;
    for (final entry in entries) {
      if (entry.id == id) return entry;
    }
    return null;
  }

  /// Les mois qui ont un paiement, du plus récent au plus ancien.
  List<String> get months => {
    for (final entry in entries) ...{entry.day.substring(0, 7), ?entry.month},
  }.toList()..sort((a, b) => b.compareTo(a));

  /// R1 : le mois du paiement, et celui du salaire.
  static bool _inPeriod(PayrollPaymentEntry entry, String? month) =>
      month == null || entry.month == month || entry.day.startsWith(month);

  List<PayrollPaymentEntry> inPeriod(String? month) => [
    for (final entry in entries)
      if (_inPeriod(entry, month)) entry,
  ];

  // ── Tuiles (R2) ───────────────────────────────────────────────────────

  PayrollPaymentsTally paid(String? month) => PayrollPaymentsTally.of(
    inPeriod(month).where((e) => e.paidInCents > 0),
    (e) => e.paidInCents,
  );

  /// Ce qui attend compte toutes périodes confondues : rien ne se cache
  /// derrière un filtre de mois.
  PayrollPaymentsTally get toApprove => PayrollPaymentsTally.of(
    entries.where((e) => e.status == PayrollPaymentStatus.submitted),
    (e) => e.amountInCents,
  );

  PayrollPaymentsTally get toReview => PayrollPaymentsTally.of(
    entries.where((e) => e.review == PayrollReviewStatus.toReview),
    (e) => e.amountInCents,
  );

  int get flaggedCount =>
      entries.where((e) => e.review == PayrollReviewStatus.flagged).length;

  PayrollPaymentsTally get toPay => PayrollPaymentsTally.of(
    entries.where((e) => e.status == PayrollPaymentStatus.approved),
    (e) => e.remainingInCents,
  );

  // ── Liste (R4 à R6) ───────────────────────────────────────────────────

  /// [labelOf] rend le libellé affiché (mois en lettres, tranche) ; [nameOf],
  /// le nom d'un agent : la recherche lit ce que l'écran montre (Q9).
  List<PayrollPaymentEntry> visible(
    PayrollPaymentsQuestion question, {
    required String Function(PayrollPaymentEntry entry) labelOf,
    required String Function(String staffMemberId) nameOf,
  }) {
    final wanted = _words(question.search);
    return [
      for (final entry in inPeriod(question.month))
        if ((question.kind == null || entry.kind == question.kind) &&
            _hasStatus(entry, question.status) &&
            _hasCircuit(entry, question) &&
            (wanted.isEmpty ||
                _matches(wanted, [
                  entry.payment?.reference ?? '',
                  labelOf(entry),
                  for (final line in entry.lines) nameOf(line.staffMemberId),
                ])))
          entry,
    ];
  }

  static bool _hasStatus(
    PayrollPaymentEntry entry,
    PayrollPaymentsStatus wanted,
  ) => switch (wanted) {
    PayrollPaymentsStatus.all => true,
    PayrollPaymentsStatus.ongoing =>
      entry.status == PayrollPaymentStatus.draft ||
          entry.status == PayrollPaymentStatus.submitted ||
          entry.status == PayrollPaymentStatus.approved,
    PayrollPaymentsStatus.toApprove =>
      entry.status == PayrollPaymentStatus.submitted,
    PayrollPaymentsStatus.toPay =>
      entry.status == PayrollPaymentStatus.approved,
    PayrollPaymentsStatus.paid => entry.isPaid,
  };

  /// Un versement historique n'a pas de circuit : il n'est d'aucun des deux.
  static bool _hasCircuit(
    PayrollPaymentEntry entry,
    PayrollPaymentsQuestion question,
  ) =>
      question.circuit == null ||
      entry.payment?.circuit == question.circuit &&
          (question.review == null || entry.review == question.review);

  static List<String> _words(String text) => [
    for (final word in SearchNormalizationHelper.normalize(text).split(' '))
      if (word.isNotEmpty) word,
  ];

  static bool _matches(List<String> wanted, List<String> texts) {
    final hay = SearchNormalizationHelper.normalize(texts.join(' '));
    return wanted.every(hay.contains);
  }

  // ── Reçu par agent (R7) ───────────────────────────────────────────────

  List<PayrollReceivedByAgent> received(
    String? month, {
    String search = '',
    required String Function(String staffMemberId) nameOf,
  }) {
    final wanted = _words(search);
    final byAgent = <String, List<(PayrollPaymentEntry, int, String)>>{};
    for (final entry in inPeriod(month)) {
      for (final line in entry.lines) {
        if (line.paidInCents <= 0) continue;
        (byAgent['${line.staffMemberId.toLowerCase()}|${entry.currency}'] ??=
                [])
            .add((entry, line.paidInCents, line.staffMemberId));
      }
    }
    int total(
      List<(PayrollPaymentEntry, int, String)> rows,
      bool Function(PayrollPaymentEntry) of,
    ) => rows.where((r) => of(r.$1)).fold(0, (sum, r) => sum + r.$2);
    return [
      for (final rows in byAgent.values)
        if (wanted.isEmpty || _matches(wanted, [nameOf(rows.first.$3)]))
          PayrollReceivedByAgent(
            staffMemberId: rows.first.$3,
            currency: rows.first.$1.currency,
            salariesInCents: total(
              rows,
              (e) => e.kind != PayrollPaymentKind.arrears,
            ),
            arrearsInCents: total(
              rows,
              (e) => e.kind == PayrollPaymentKind.arrears,
            ),
            payments: [for (final (entry, amount, _) in rows) (entry, amount)],
          ),
    ]..sort((a, b) {
      final byCurrency = compareCurrencies(a.currency, b.currency);
      if (byCurrency != 0) return byCurrency;
      final byTotal = b.totalInCents.compareTo(a.totalInCents);
      return byTotal != 0
          ? byTotal
          : nameOf(a.staffMemberId).compareTo(nameOf(b.staffMemberId));
    });
  }

  // ── Montants ──────────────────────────────────────────────────────────

  /// Les dollars d'abord, puis l'ordre des codes ; jamais de conversion.
  static int compareCurrencies(String a, String b) {
    if (a == b) return 0;
    if (a == CurrencyCode.usd) return -1;
    if (b == CurrencyCode.usd) return 1;
    return a.compareTo(b);
  }

  static Map<String, int> sum(Iterable<(String, int)> amounts) {
    final totals = <String, int>{};
    for (final (currency, cents) in amounts) {
      totals[currency] = (totals[currency] ?? 0) + cents;
    }
    return {
      for (final currency in totals.keys.toList()..sort(compareCurrencies))
        currency: totals[currency]!,
    };
  }
}
