import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_entry.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_ledger.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payout_plan.dart';

/// Les fonds en caisse face à un paiement (contrat §3.1) — un avertissement,
/// jamais un blocage : la caisse ne connaît que les espèces, et peut être en
/// retard.
class PayrollCashForecast extends Equatable {
  final String currency;

  /// Ce que le paiement demande, par mode.
  final Map<PayoutMode, int> needs;

  /// Le solde de la caisse d'espèces ; `null` : inconnu (hors ligne, sans
  /// `treasury.read`, sans caisse). Inconnu ne veut pas dire insuffisant.
  final int? balanceInCents;

  /// Les espèces que d'autres paiements approuvés doivent encore sortir.
  final int committedInCents;

  const PayrollCashForecast({
    required this.currency,
    required this.needs,
    required this.balanceInCents,
    required this.committedInCents,
  });

  factory PayrollCashForecast.of(
    PayrollPaymentLedger ledger, {
    required String currency,
    required Map<PayoutMode, int> needs,
    required int? balanceInCents,
    String? except,
  }) => PayrollCashForecast(
    currency: currency,
    needs: needs,
    balanceInCents: balanceInCents,
    committedInCents: committed(ledger, currency, except: except),
  );

  /// Le même pour un paiement déjà fait : ce qu'il lui reste à remettre.
  factory PayrollCashForecast.ofEntry(
    PayrollPaymentLedger ledger,
    PayrollPaymentEntry entry, {
    required int? balanceInCents,
  }) {
    final needs = <PayoutMode, int>{};
    for (final line in entry.lines) {
      final mode =
          line.line?.plannedMode ??
          PayrollPayoutRow.modeOf(ledger.snapshot, line.staffMemberId);
      final cents = entry.status == PayrollPaymentStatus.approved
          ? line.remainingInCents
          : line.amountInCents;
      needs[mode] = (needs[mode] ?? 0) + cents;
    }
    return PayrollCashForecast.of(
      ledger,
      currency: entry.currency,
      needs: needs,
      balanceInCents: balanceInCents,
      except: entry.id,
    );
  }

  static int committed(
    PayrollPaymentLedger ledger,
    String currency, {
    String? except,
  }) {
    var total = 0;
    for (final payment in ledger.book.payments) {
      if (payment.id == except ||
          payment.currency != currency ||
          payment.status != PayrollPaymentStatus.approved) {
        continue;
      }
      for (final line in payment.lines) {
        if ((line.plannedMode ?? PayoutMode.cash) != PayoutMode.cash) continue;
        for (final item in line.items) {
          total += ledger.remainingOf(item, line.staffMemberId);
        }
      }
    }
    return total;
  }

  int get cashInCents => needs[PayoutMode.cash] ?? 0;

  int get totalInCents => needs.values.fold(0, (sum, cents) => sum + cents);

  /// Le solde, moins les espèces déjà promises.
  int? get availableInCents {
    final balance = balanceInCents;
    return balance == null ? null : balance - committedInCents;
  }

  int? get afterInCents {
    final available = availableInCents;
    return available == null ? null : available - cashInCents;
  }

  bool get isShort => (afterInCents ?? 0) < 0;

  @override
  List<Object?> get props => [
    currency,
    needs,
    balanceInCents,
    committedInCents,
  ];
}
