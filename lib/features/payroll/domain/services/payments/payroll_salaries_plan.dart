import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_drafts.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_line.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_checks.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_ledger.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_share.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payout_plan.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_month.dart';

enum PayrollPayableState { toPay, partial, paid }

/// Un mois que l'on peut choisir de payer : ce qui reste dû, ce qui est versé
/// ou réservé, et ce qui le retient.
class PayrollPayableMonth extends Equatable {
  final String month;

  /// Par devise, dans l'ordre des devises de l'école.
  final Map<String, int> due;
  final Map<String, int> engaged;

  /// `null` : il se paie.
  final Failure? blocker;

  const PayrollPayableMonth({
    required this.month,
    required this.due,
    required this.engaged,
    this.blocker,
  });

  static int _sum(Map<String, int> amounts) =>
      amounts.values.fold(0, (sum, cents) => sum + cents);

  PayrollPayableState get state => _sum(due) == 0
      ? PayrollPayableState.paid
      : _sum(engaged) == 0
      ? PayrollPayableState.toPay
      : PayrollPayableState.partial;

  /// La part déjà versée ou réservée, dans la devise qui en a le moins.
  double get progress => [
    for (final MapEntry(key: currency, value: left) in due.entries)
      switch ((engaged[currency] ?? 0) + left) {
        0 => 1.0,
        final total => (engaged[currency] ?? 0) / total,
      },
  ].fold(1.0, (least, part) => part < least ? part : least);

  bool get canPay => blocker == null && _sum(due) > 0;

  @override
  List<Object?> get props => [month, due, engaged, blocker];
}

/// Un agent du mois, dans un paiement en préparation.
class PayrollSalaryRow extends Equatable {
  final PayrollLine line;

  /// Encore dû : le net, moins ce qui est versé ou réservé ailleurs.
  final int dueInCents;
  final int engagedInCents;
  final int amountInCents;
  final bool adjusted;
  final bool selected;
  final PayoutMode mode;

  const PayrollSalaryRow({
    required this.line,
    required this.dueInCents,
    required this.engagedInCents,
    required this.amountInCents,
    required this.adjusted,
    required this.selected,
    required this.mode,
  });

  String get staffMemberId => line.staffMemberId;

  /// La part qui devient un arriéré.
  int get leftInCents => dueInCents - amountInCents;

  bool get isSettled => dueInCents <= 0;

  /// Dans le paiement : coché, avec un montant.
  bool get isPaid => selected && amountInCents > 0;

  int get sharePercent => dueInCents <= 0
      ? 0
      : (amountInCents * 100 / dueInCents).round().clamp(0, 100);

  @override
  List<Object?> get props => [
    line,
    dueInCents,
    engagedInCents,
    amountInCents,
    adjusted,
    selected,
    mode,
  ];
}

/// Les choix d'un paiement de salaires (spec wz) : le mois, les agents, la
/// part, l'arrondi, les montants corrigés et les modes.
class PayrollSalariesChoices extends Equatable {
  final String month;
  final String currency;

  /// Les agents cochés, en minuscules ; `null` : tous ceux à qui il est dû.
  final Set<String>? selection;
  final int sharePercent;
  final int roundingStepInCents;

  /// Corrigés à la main, par agent en minuscules.
  final Map<String, int> adjusted;
  final Map<String, PayoutMode> modes;

  /// Le brouillon repris.
  final String? draftId;

  const PayrollSalariesChoices({
    required this.month,
    required this.currency,
    required this.sharePercent,
    required this.roundingStepInCents,
    this.selection,
    this.adjusted = const {},
    this.modes = const {},
    this.draftId,
  });

  /// Les choix d'un brouillon, repris tels quels.
  factory PayrollSalariesChoices.of(PayrollPayment payment) =>
      PayrollSalariesChoices(
        month: payment.month!,
        currency: payment.currency,
        sharePercent: payment.sharePercent,
        roundingStepInCents: payment.roundingStepInCents,
        selection: {
          for (final line in payment.lines) line.staffMemberId.toLowerCase(),
        },
        adjusted: {
          for (final line in payment.lines)
            if (line.adjusted)
              line.staffMemberId.toLowerCase(): line.amountInCents,
        },
        modes: {
          for (final line in payment.lines)
            line.staffMemberId.toLowerCase(): ?line.plannedMode,
        },
        draftId: payment.id,
      );

  PayrollSalariesChoices copyWith({
    Set<String>? Function()? selection,
    int? sharePercent,
    int? roundingStepInCents,
    Map<String, int>? adjusted,
    Map<String, PayoutMode>? modes,
  }) => PayrollSalariesChoices(
    month: month,
    currency: currency,
    draftId: draftId,
    selection: selection == null ? this.selection : selection(),
    sharePercent: sharePercent ?? this.sharePercent,
    roundingStepInCents: roundingStepInCents ?? this.roundingStepInCents,
    adjusted: adjusted ?? this.adjusted,
    modes: modes ?? this.modes,
  );

  /// Un montant saisi, borné au dû ; `null` : revenir à la part.
  PayrollSalariesChoices adjust(PayrollSalaryRow row, int? cents) => copyWith(
    adjusted: {
      for (final entry in adjusted.entries)
        if (entry.key != row.staffMemberId.toLowerCase())
          entry.key: entry.value,
      if (cents != null)
        row.staffMemberId.toLowerCase(): cents.clamp(0, row.dueInCents),
    },
  );

  PayrollSalariesChoices payBy(String staffMemberId, PayoutMode mode) =>
      copyWith(modes: {...modes, staffMemberId.toLowerCase(): mode});

  @override
  List<Object?> get props => [
    month,
    currency,
    selection,
    sharePercent,
    roundingStepInCents,
    adjusted,
    modes,
    draftId,
  ];
}

/// Un paiement de salaires en préparation, calculé sur le livre du moment :
/// il suit le calcul du mois et les versements qui arrivent.
class PayrollSalariesPlan extends Equatable {
  final PayrollSalariesChoices choices;

  /// Tous les agents du mois dans cette devise, soldés compris, du plus dû au
  /// moins dû.
  final List<PayrollSalaryRow> rows;

  const PayrollSalariesPlan(this.choices, this.rows);

  /// Combien de mois en arrière se proposent.
  static const int _monthsBack = 6;

  factory PayrollSalariesPlan.of(
    PayrollPaymentLedger ledger,
    PayrollSalariesChoices choices,
  ) {
    final variables = ledger.snapshot.variables[choices.month] ?? const {};
    final rows =
        [
          for (final line in _linesOf(ledger, choices.month))
            if (line.currency == choices.currency)
              () {
                final key = line.staffMemberId.toLowerCase();
                final available = ledger.availableOf(
                  line,
                  except: choices.draftId,
                );
                final due = available.availableInCents;
                final engaged =
                    available.paidInCents + available.reservedInCents;
                final typed = choices.adjusted[key];
                return PayrollSalaryRow(
                  line: line,
                  dueInCents: due,
                  engagedInCents: engaged,
                  // Un dû qui baisse emporte le montant saisi avec lui.
                  amountInCents: typed != null
                      ? typed.clamp(0, due)
                      : PayrollPaymentShare.amountOf(
                          availableInCents: due,
                          sharePercent: choices.sharePercent,
                          roundingStepInCents: choices.roundingStepInCents,
                          fixedPayoutInCents:
                              variables[line.staffMemberId]?.fixedPayoutInCents,
                          committedInCents: engaged,
                        ),
                  adjusted: typed != null,
                  selected:
                      due > 0 && (choices.selection?.contains(key) ?? true),
                  mode:
                      choices.modes[key] ??
                      PayrollPayoutRow.modeOf(
                        ledger.snapshot,
                        line.staffMemberId,
                      ),
                );
              }(),
        ]..sort((a, b) {
          final byDue = b.dueInCents.compareTo(a.dueInCents);
          return byDue != 0
              ? byDue
              : a.staffMemberId.compareTo(b.staffMemberId);
        });
    return PayrollSalariesPlan(choices, rows);
  }

  /// Une ligne figée avant la v2 n'entre pas : on pouvait la payer sans
  /// enregistrer le versement, son reste n'est pas sûr.
  static List<PayrollLine> _linesOf(PayrollPaymentLedger ledger, String month) {
    final lines = ledger.isLocked(month)
        ? ledger.snapshot.frozenLines[month] ?? const <PayrollLine>[]
        : PayrollPaymentChecks(ledger).viewOf(month).lines;
    return [
      for (final line in lines)
        if (line.formulaVersion >= 2) line,
    ];
  }

  /// Les mois à proposer, du plus récent au plus ancien ; [wanted] y est
  /// toujours. Un mois jamais verrouillé derrière un mois verrouillé ne se
  /// paie plus : il ne se montre pas.
  static List<PayrollPayableMonth> months(
    PayrollPaymentLedger ledger, {
    required String currentMonth,
    String? wanted,
    String? except,
  }) {
    final checks = PayrollPaymentChecks(ledger);
    final lastLocked = ledger.snapshot.headers.values
        .where((header) => header.status == PayrollStatus.validated)
        .fold('', (last, h) => h.month.compareTo(last) > 0 ? h.month : last);
    final result = <PayrollPayableMonth>[];
    final candidates = {
      for (var back = 0; back < _monthsBack; back++)
        PayrollMonth.add(currentMonth, -back),
      ?wanted,
    }.toList()..sort((a, b) => b.compareTo(a));
    for (final month in candidates) {
      final locked = ledger.isLocked(month);
      if (month != wanted && !locked && month.compareTo(lastLocked) < 0) {
        continue;
      }
      final due = <String, int>{};
      final engaged = <String, int>{};
      for (final line in _linesOf(ledger, month)) {
        final available = ledger.availableOf(line, except: except);
        due.update(
          line.currency,
          (sum) => sum + available.availableInCents,
          ifAbsent: () => available.availableInCents,
        );
        final taken = available.paidInCents + available.reservedInCents;
        engaged.update(
          line.currency,
          (sum) => sum + taken,
          ifAbsent: () => taken,
        );
      }
      if (due.isEmpty && month != wanted) continue;
      result.add(
        PayrollPayableMonth(
          month: month,
          due: due,
          engaged: engaged,
          blocker: checks.monthFailure(month),
        ),
      );
    }
    return result;
  }

  // ── Totaux : les agents cochés seulement ──────────────────────────────

  Iterable<PayrollSalaryRow> get selected => rows.where((row) => row.selected);

  List<PayrollSalaryRow> get paid => [
    for (final row in rows)
      if (row.isPaid) row,
  ];

  int get dueInCents => selected.fold(0, (sum, row) => sum + row.dueInCents);
  int get amountInCents =>
      selected.fold(0, (sum, row) => sum + row.amountInCents);
  int get leftInCents => dueInCents - amountInCents;
  int get adjustedCount => selected.where((row) => row.adjusted).length;

  Map<PayoutMode, int> get needs {
    final needs = <PayoutMode, int>{};
    for (final row in paid) {
      needs[row.mode] = (needs[row.mode] ?? 0) + row.amountInCents;
    }
    return needs;
  }

  /// La plus grande part, au plus celle choisie, dont les espèces tiennent
  /// dans [cashInCents] ; `null` : même 1 % n'y tient pas. Les montants
  /// corrigés à la main reviennent à la part.
  static PayrollSalariesPlan? fitted(
    PayrollPaymentLedger ledger,
    PayrollSalariesChoices choices,
    int cashInCents,
  ) {
    for (var share = choices.sharePercent; share >= 1; share--) {
      final plan = PayrollSalariesPlan.of(
        ledger,
        choices.copyWith(sharePercent: share, adjusted: const {}),
      );
      if ((plan.needs[PayoutMode.cash] ?? 0) <= cashInCents) {
        return plan.paid.isEmpty ? null : plan;
      }
    }
    return null;
  }

  PayrollPaymentDraft get draft => PayrollPaymentDraft(
    id: choices.draftId,
    kind: PayrollPaymentKind.salaries,
    month: choices.month,
    currency: choices.currency,
    sharePercent: choices.sharePercent,
    roundingStepInCents: choices.roundingStepInCents,
    lines: [
      for (final row in paid)
        PayrollPaymentLine(
          staffMemberId: row.staffMemberId,
          adjusted: row.adjusted,
          plannedMode: row.mode,
          items: [
            PayrollPaymentItem(
              source: PayrollItemSource.payroll,
              key: choices.month,
              dueInCents: row.dueInCents,
              amountInCents: row.amountInCents,
            ),
          ],
        ),
    ],
  );

  @override
  List<Object?> get props => [choices, rows];
}
