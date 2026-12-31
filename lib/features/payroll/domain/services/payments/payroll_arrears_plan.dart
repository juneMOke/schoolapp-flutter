import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_drafts.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_arrears_allocation.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_ledger.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payout_plan.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_arrears.dart';

/// Ce que l'école doit à un agent, et ce que ce paiement lui en verse.
class PayrollArrearsRow extends Equatable {
  final String staffMemberId;

  /// Dans l'ordre où ils se paient.
  final List<PayrollAllocatable> items;

  /// Par arriéré, le disponible entier que le serveur compare : du mois en
  /// cours, seule la part différée est un arriéré.
  final Map<String, int> availables;
  final bool selected;
  final int amountInCents;
  final PayoutMode mode;

  const PayrollArrearsRow({
    required this.staffMemberId,
    required this.items,
    required this.availables,
    required this.selected,
    required this.amountInCents,
    required this.mode,
  });

  int get dueInCents => items.fold(0, (sum, item) => sum + item.dueInCents);

  int get leftInCents => dueInCents - (selected ? amountInCents : 0);

  bool get isPaid => selected && amountInCents > 0;

  bool get prioritized => items.any((item) => item.prioritized);

  @override
  List<Object?> get props => [
    staffMemberId,
    items,
    availables,
    selected,
    amountInCents,
    mode,
  ];
}

/// Les choix d'un paiement d'arriérés.
class PayrollArrearsChoices extends Equatable {
  final String currency;

  /// Les agents cochés, en minuscules ; `null` : tous.
  final Set<String>? selection;

  /// Le montant saisi par agent ; absent : tout son dû.
  final Map<String, int> amounts;
  final Map<String, PayoutMode> modes;
  final String? draftId;

  const PayrollArrearsChoices({
    required this.currency,
    this.selection,
    this.amounts = const {},
    this.modes = const {},
    this.draftId,
  });

  factory PayrollArrearsChoices.of(PayrollPayment payment) =>
      PayrollArrearsChoices(
        currency: payment.currency,
        selection: {
          for (final line in payment.lines) line.staffMemberId.toLowerCase(),
        },
        amounts: {
          for (final line in payment.lines)
            line.staffMemberId.toLowerCase(): line.amountInCents,
        },
        modes: {
          for (final line in payment.lines)
            line.staffMemberId.toLowerCase(): ?line.plannedMode,
        },
        draftId: payment.id,
      );

  PayrollArrearsChoices copyWith({
    Set<String>? Function()? selection,
    Map<String, int>? amounts,
    Map<String, PayoutMode>? modes,
  }) => PayrollArrearsChoices(
    currency: currency,
    draftId: draftId,
    selection: selection == null ? this.selection : selection(),
    amounts: amounts ?? this.amounts,
    modes: modes ?? this.modes,
  );

  @override
  List<Object?> get props => [currency, selection, amounts, modes, draftId];
}

/// Un paiement d'arriérés en préparation : le montant d'un agent se répartit
/// entre ses mois dans l'ordre réglé par l'école (contrat §3.3).
class PayrollArrearsPlan extends Equatable {
  final PayrollArrearsChoices choices;
  final PayrollArrearsOrder order;

  /// Du mois le plus ancien au plus récent.
  final List<PayrollArrearsRow> rows;

  const PayrollArrearsPlan(this.choices, this.order, this.rows);

  factory PayrollArrearsPlan.of(
    PayrollPaymentLedger ledger,
    PayrollArrearsChoices choices, {
    required String currentMonth,
  }) {
    final order = ledger.snapshot.settings.payments.arrearsOrder;
    final due = _dueOf(
      ledger,
      currency: choices.currency,
      currentMonth: currentMonth,
      except: choices.draftId,
    );
    final rows =
        [
          for (final MapEntry(key: staff, value: found) in due.entries)
            () {
              final key = staff.toLowerCase();
              final items = [for (final (item, _) in found) item];
              final total = items.fold(0, (sum, item) => sum + item.dueInCents);
              return PayrollArrearsRow(
                staffMemberId: staff,
                items: PayrollArrearsAllocation.sorted(items, order),
                availables: {for (final (item, free) in found) item.id: free},
                selected: choices.selection?.contains(key) ?? true,
                amountInCents: (choices.amounts[key] ?? total).clamp(0, total),
                mode:
                    choices.modes[key] ??
                    PayrollPayoutRow.modeOf(ledger.snapshot, staff),
              );
            }(),
        ]..sort((a, b) {
          final first = order == PayrollArrearsOrder.priorityFirst;
          if (first && a.prioritized != b.prioritized) {
            return a.prioritized ? -1 : 1;
          }
          final byMonth = _oldest(a).compareTo(_oldest(b));
          if (byMonth != 0) return byMonth;
          final byDue = b.dueInCents.compareTo(a.dueInCents);
          return byDue != 0
              ? byDue
              : a.staffMemberId.compareTo(b.staffMemberId);
        });
    return PayrollArrearsPlan(choices, order, rows);
  }

  static String _oldest(PayrollArrearsRow row) => row.items
      .map((item) => item.month)
      .reduce((a, b) => a.compareTo(b) <= 0 ? a : b);

  /// Les devises dans lesquelles l'école doit de l'argent.
  static List<String> currencies(
    PayrollPaymentLedger ledger, {
    required String currentMonth,
    String? except,
  }) {
    final all = {
      for (final agent in PayrollArrears.of(
        ledger.snapshot,
        currentMonth: currentMonth,
      ))
        ...agent.currencies,
      for (final arrear in ledger.book.manualArrears) arrear.currency,
    };
    return [
      for (final currency in all)
        if (_dueOf(
          ledger,
          currency: currency,
          currentMonth: currentMonth,
          except: except,
        ).isNotEmpty)
          currency,
    ]..sort((a, b) => b.compareTo(a));
  }

  /// Le disponible de chaque arriéré, par agent : son dû, moins ce qu'un autre
  /// paiement réserve déjà.
  static Map<String, List<(PayrollAllocatable, int)>> _dueOf(
    PayrollPaymentLedger ledger, {
    required String currency,
    required String currentMonth,
    String? except,
  }) {
    final byStaff = <String, List<(PayrollAllocatable, int)>>{};
    void add(String staff, PayrollAllocatable item, int available) {
      if (item.dueInCents <= 0) return;
      final known = byStaff.keys.firstWhere(
        (id) => id.toLowerCase() == staff.toLowerCase(),
        orElse: () => staff,
      );
      (byStaff[known] ??= []).add((item, available));
    }

    for (final agent in PayrollArrears.of(
      ledger.snapshot,
      currentMonth: currentMonth,
    )) {
      for (final arrear in agent.months) {
        if (arrear.currency != currency) continue;
        final available = ledger
            .availableOf(arrear.line, except: except)
            .availableInCents;
        add(agent.staffMemberId, (
          id: arrear.month,
          source: PayrollItemSource.payroll,
          month: arrear.month,
          dueInCents: available < arrear.dueInCents
              ? available
              : arrear.dueInCents,
          prioritized: arrear.prioritized,
        ), available);
      }
    }
    for (final arrear in ledger.book.manualArrears) {
      if (arrear.isDeleted || arrear.currency != currency) continue;
      for (final staff in arrear.staffMemberIds) {
        final available = ledger
            .availableOfManual(arrear, staff, except: except)
            .availableInCents;
        add(staff, (
          id: arrear.id,
          source: PayrollItemSource.manual,
          month: arrear.originMonth,
          dueInCents: available,
          prioritized: false,
        ), available);
      }
    }
    return byStaff;
  }

  List<PayrollArrearsRow> get paid => [
    for (final row in rows)
      if (row.isPaid) row,
  ];

  /// Toute la dette dans cette devise, cochée ou non.
  int get debtInCents => rows.fold(0, (sum, row) => sum + row.dueInCents);
  int get selectedDueInCents =>
      rows.where((r) => r.selected).fold(0, (sum, row) => sum + row.dueInCents);
  int get selectedCount => rows.where((row) => row.selected).length;
  int get amountInCents => paid.fold(0, (sum, row) => sum + row.amountInCents);
  int get leftInCents => debtInCents - amountInCents;

  Map<PayoutMode, int> get needs {
    final needs = <PayoutMode, int>{};
    for (final row in paid) {
      needs[row.mode] = (needs[row.mode] ?? 0) + row.amountInCents;
    }
    return needs;
  }

  PayrollPaymentDraft get draft => PayrollPaymentDraft(
    id: choices.draftId,
    kind: PayrollPaymentKind.arrears,
    currency: choices.currency,
    lines: [
      for (final row in paid)
        PayrollPaymentLine(
          staffMemberId: row.staffMemberId,
          adjusted: row.amountInCents != row.dueInCents,
          plannedMode: row.mode,
          items: [
            for (final part in PayrollArrearsAllocation.split(
              amountInCents: row.amountInCents,
              order: order,
              arrears: row.items,
            ))
              () {
                final item = row.items.firstWhere((i) => i.id == part.id);
                return PayrollPaymentItem(
                  source: item.source,
                  key: item.id,
                  dueInCents: row.availables[item.id] ?? item.dueInCents,
                  amountInCents: part.amountInCents,
                );
              }(),
          ],
        ),
    ],
  );

  @override
  List<Object?> get props => [choices, order, rows];
}
