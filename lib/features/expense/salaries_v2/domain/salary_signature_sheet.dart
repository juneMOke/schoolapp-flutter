import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_order.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_disbursement.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';

/// Ce que la feuille porte : la part décidée ce mois, ou tout le reste du net
/// pour solder un différé.
enum SalarySheetAmount {
  decided('DECIDED'),
  remaining('REMAINING');

  const SalarySheetAmount(this.wire);

  final String wire;
}

/// La feuille d'émargement d'un ordre (contrat §10.1) : ce qu'elle porterait,
/// et ce que le serveur ignore encore. Elle s'imprime avant de verser.
class SalarySignatureSheet extends Equatable {
  final SalarySheetAmount amount;
  final int agents;

  /// Versements ou annulations du mois encore dans la file : imprimée
  /// maintenant, la feuille ferait payer deux fois.
  final int waiting;

  /// Versements refusés par le serveur : la feuille ne les déduira pas.
  final int refused;

  const SalarySignatureSheet({
    required this.amount,
    required this.agents,
    required this.waiting,
    required this.refused,
  });

  bool get isReady => waiting == 0;

  /// `null` : le mois n'est pas validé, ou personne n'est à payer en espèces.
  static SalarySignatureSheet? of(
    SalaryOrder order,
    Iterable<PayrollDisbursement> disbursements,
  ) {
    if (!order.isValidated) return null;
    // La règle du serveur : le mode préféré, pas celui du dernier versement.
    final cash = order.agents.where(
      (a) =>
          a.remainingInCents > 0 &&
          (a.profile.preferredMode ?? PayoutMode.cash) == PayoutMode.cash,
    );
    if (cash.isEmpty) return null;
    final decided = cash
        .where((a) => a.settlement.plannedRemainingInCents > 0)
        .length;
    final month = disbursements.where((d) => d.month == order.month);
    return SalarySignatureSheet(
      amount: decided > 0
          ? SalarySheetAmount.decided
          : SalarySheetAmount.remaining,
      agents: decided > 0 ? decided : cash.length,
      waiting: month
          .where(
            (d) =>
                d.syncState == RecordSyncState.pending ||
                d.cancellation?.syncState == RecordSyncState.pending,
          )
          .length,
      refused: month
          .where(
            (d) =>
                d.syncState == RecordSyncState.failed && d.cancellation == null,
          )
          .length,
    );
  }

  @override
  List<Object?> get props => [amount, agents, waiting, refused];
}

/// Le PDF de la feuille. Lève une erreur réseau telle quelle : l'appelant la
/// garde par `guardOnline`.
abstract interface class SalarySignatureSheetSource {
  Future<PrintableDocument> sheet(String month, SalarySheetAmount amount);
}
