import 'package:school_app_flutter/features/payroll/domain/entities/payments/manual_arrear.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_debt.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_arrear.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_line.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_ledger.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_arrears.dart';

/// Le registre des arriérés (Paie v2) : salaires figés pas encore soldés et
/// arriérés créés à la main, agent par agent. Il se tient à la même lecture que
/// le total de [PayrollPaymentLedger] :
/// `total = somme des arriérés + mois en cours` ([currentMonthDue]).
class PayrollDebtRegister {
  final PayrollPaymentLedger ledger;
  final String currentMonth;

  /// Du mois le plus ancien au plus récent, puis le plus gros montant.
  final List<PayrollDebtor> debtors;

  /// Par devise : ce qui reste à verser sur le mois en cours, hors différé
  /// décidé. C'est dû, mais ce n'est pas en retard : cela se verse dans
  /// Paiements.
  final Map<String, int> currentMonthDue;

  const PayrollDebtRegister._({
    required this.ledger,
    required this.currentMonth,
    required this.debtors,
    required this.currentMonthDue,
  });

  factory PayrollDebtRegister.of(
    PayrollPaymentLedger ledger, {
    required String currentMonth,
  }) {
    final byStaff = <String, (String, List<PayrollDebt>)>{};
    final pending = <String, int>{};
    void add(String staff, PayrollDebt debt) =>
        (byStaff[staff.toLowerCase()] ??= (staff, [])).$2.add(debt);

    for (final entry in ledger.snapshot.frozenLines.entries) {
      if (!ledger.isLocked(entry.key)) continue;
      for (final line in entry.value) {
        final left = ledger.leftOf(line);
        if (left <= 0) continue;
        final progress = ledger.progressOf(line);
        final deferred = progress.deferredInCents;
        final isCurrent = entry.key.compareTo(currentMonth) >= 0;
        final due = isCurrent ? deferred : left;
        if (due < left) {
          pending[line.currency] = (pending[line.currency] ?? 0) + left - due;
        }
        if (due > 0) {
          // Différé seulement si tout le reste l'est : une part décidée et
          // jamais remise reste un impayé.
          final decided = isCurrent || progress.unpaidInCents == 0;
          add(line.staffMemberId, _salary(ledger, line, due, decided));
        }
      }
    }
    for (final arrear in ledger.book.manualArrears) {
      if (arrear.status != ManualArrearStatus.approved) continue;
      for (final id in arrear.staffMemberIds) {
        final due = arrear.remainingOf(id);
        if (due > 0) add(id, _manual(ledger, arrear, id, due));
      }
    }

    final debtors =
        [
          for (final (staff, debts) in byStaff.values)
            PayrollDebtor(staffMemberId: staff, debts: debts..sort(_byAge)),
        ]..sort((a, b) {
          final byMonth = a.oldestMonth.compareTo(b.oldestMonth);
          if (byMonth != 0) return byMonth;
          final byAmount = _sum(b).compareTo(_sum(a));
          return byAmount != 0
              ? byAmount
              : a.staffMemberId.compareTo(b.staffMemberId);
        });
    return PayrollDebtRegister._(
      ledger: ledger,
      currentMonth: currentMonth,
      debtors: debtors,
      currentMonthDue: pending,
    );
  }

  static PayrollDebt _salary(
    PayrollPaymentLedger ledger,
    PayrollLine line,
    int due,
    bool deferred,
  ) {
    final paid = ledger.paidOf(line);
    final origin = deferred
        ? PayrollDebtOrigin.deferred
        : paid > 0
        ? PayrollDebtOrigin.partial
        : PayrollDebtOrigin.unpaid;
    final snapshot = ledger.snapshot;
    final share = ledger.decisionOf(line)?.sharePercent;
    final available = ledger.availableOf(line).availableInCents;
    return PayrollDebt(
      salary: PayrollArrear(
        line: line,
        validationGestureId:
            snapshot.headers[line.month]?.validationGestureId ?? '',
        paidInCents: paid,
        dueInCents: due,
        origin: switch (origin) {
          PayrollDebtOrigin.deferred => PayrollArrearOrigin.deferred,
          PayrollDebtOrigin.partial => PayrollArrearOrigin.partial,
          _ => PayrollArrearOrigin.unpaid,
        },
        prioritized: snapshot.arrearsPriorities.contains(
          PayrollArrears.priorityKey(line.month, line.staffMemberId),
        ),
        reason: line.payout?.reason ?? _typedReason(snapshot, line),
      ),
      month: line.month,
      currency: line.currency,
      netInCents: line.netInCents,
      paidInCents: paid,
      dueInCents: due,
      availableInCents: available < due ? available : due,
      origin: origin,
      paidSharePercent: share == null || share >= 100 ? null : share,
    );
  }

  /// Le motif saisi, pour une ligne figée avant qu'elle ne le porte.
  static String? _typedReason(PayrollSnapshot snapshot, PayrollLine line) {
    if (!(line.payout?.fixed ?? false)) {
      return snapshot.payoutPolicies[line.month]?.reason;
    }
    final month = snapshot.variables[line.month];
    return month?[line.staffMemberId]?.fixedPayoutReason;
  }

  static PayrollDebt _manual(
    PayrollPaymentLedger ledger,
    ManualArrear arrear,
    String staff,
    int due,
  ) => PayrollDebt(
    manual: arrear,
    month: arrear.originMonth,
    currency: arrear.currency,
    netInCents: arrear.amountPerStaffInCents,
    paidInCents: arrear.paidTo(staff),
    dueInCents: due,
    availableInCents: ledger.availableOfManual(arrear, staff).availableInCents,
    origin: PayrollDebtOrigin.manual,
  );

  /// L'ordre de règlement (§3.3) : le mois, puis la paie avant la main, puis
  /// l'identifiant.
  static int _byAge(PayrollDebt a, PayrollDebt b) {
    final byMonth = a.month.compareTo(b.month);
    if (byMonth != 0) return byMonth;
    if ((a.manual == null) != (b.manual == null)) {
      return a.manual == null ? -1 : 1;
    }
    return (a.manual?.id ?? '').compareTo(b.manual?.id ?? '');
  }

  static int _sum(PayrollDebtor debtor) =>
      debtor.debts.fold(0, (sum, debt) => sum + debt.dueInCents);

  bool get isEmpty => debtors.isEmpty;

  /// Toutes les devises dues, mois en cours compris.
  List<String> get currencies => ledger.dueCurrencies;

  /// La dette salariale, la même dans Paiements, Arriérés et Dossiers (§5).
  int totalIn(String currency) => ledger.totalDueInCents(currency);

  /// Les arriérés d'une origine ; toutes si [origins] est vide.
  int sumIn(
    String currency, {
    Set<PayrollDebtOrigin> origins = const {},
    Iterable<PayrollDebtor>? among,
  }) => (among ?? debtors)
      .expand((debtor) => debtor.debts)
      .where(
        (debt) =>
            debt.currency == currency &&
            (origins.isEmpty || origins.contains(debt.origin)),
      )
      .fold(0, (sum, debt) => sum + debt.dueInCents);

  String? get oldestMonth => debtors.firstOrNull?.oldestMonth;

  PayrollDebtor? debtor(String staffMemberId) {
    final wanted = staffMemberId.toLowerCase();
    return debtors
        .where((d) => d.staffMemberId.toLowerCase() == wanted)
        .firstOrNull;
  }
}
