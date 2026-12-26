import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/money/amount_input.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_contract.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_contract_draft.dart';

/// Ce qu'un enregistrement fait au contrat d'un agent.
sealed class StaffContractChange extends Equatable {
  const StaffContractChange();

  @override
  List<Object?> get props => const [];
}

/// Rien n'a bougé : aucun envoi.
class NoStaffContractChange extends StaffContractChange {
  const NoStaffContractChange();
}

/// Une date d'effet neuve : une période de plus, l'ancienne reste intacte.
class NewStaffContractPeriod extends StaffContractChange {
  const NewStaffContractPeriod();
}

/// La date d'effet d'une période qui existe, avec un autre contenu : elle est
/// corrigée, sinon deux périodes vivantes commenceraient le même jour.
class CorrectStaffContractPeriod extends StaffContractChange {
  final StaffContract original;

  const CorrectStaffContractPeriod(this.original);

  @override
  List<Object?> get props => [original];
}

/// Décide entre rien, une nouvelle période et une correction — fonction pure.
abstract final class StaffContractChanges {
  /// Les périodes qui comptent : ni corrigées, ni refusées par le serveur.
  static List<StaffContract> live(List<StaffContract> contracts) => [
    for (final contract in contracts)
      if (!contract.isCorrected && contract.syncState != RecordSyncState.failed)
        contract,
  ];

  /// La période que la page montre et préremplit : celle en vigueur le jour
  /// [day], à défaut la prochaine à commencer, à défaut la dernière finie.
  static StaffContract? currentAt(List<StaffContract> contracts, String day) {
    final sorted = live(contracts)
      ..sort((a, b) => a.effectiveFrom.compareTo(b.effectiveFrom));
    StaffContract? running;
    StaffContract? past;
    StaffContract? future;
    for (final contract in sorted) {
      if (contract.effectiveFrom.compareTo(day) > 0) {
        future ??= contract;
        continue;
      }
      final endsOn = contract.endsOn;
      if (endsOn != null && endsOn.compareTo(day) < 0) {
        past = contract;
      } else {
        running = contract;
      }
    }
    return running ?? future ?? past;
  }

  /// [opening] est le contrat tel que la page l'a ouvert : une saisie qui n'en
  /// diffère pas n'envoie rien, quelle que soit la date proposée par défaut.
  static StaffContractChange decide({
    required StaffContractDraft draft,
    required StaffContractDraft opening,
    required List<StaffContract> contracts,
  }) {
    if (_sameTerms(draft, opening) &&
        draft.effectiveFrom == opening.effectiveFrom) {
      return const NoStaffContractChange();
    }
    for (final contract in live(contracts)) {
      if (contract.effectiveFrom != draft.effectiveFrom) continue;
      final existing = StaffContractDraft.of(
        contract,
        amountText: AmountInput.fromCents,
      );
      return _sameTerms(draft, existing)
          ? const NoStaffContractChange()
          : CorrectStaffContractPeriod(contract);
    }
    return const NewStaffContractPeriod();
  }

  /// Les mêmes termes, date d'effet et motif mis à part. Les montants se
  /// comparent en centimes : « 320 » et « 320,00 » sont le même salaire. Un
  /// champ que le statut n'utilise pas ne compte pas.
  static bool _sameTerms(StaffContractDraft a, StaffContractDraft b) =>
      a.kind == b.kind &&
      a.endsOn == b.endsOn &&
      (!a.isVacataire || a.payMode == b.payMode) &&
      (a.isConventionne
          ? a.secopeNumber.trim() == b.secopeNumber.trim() &&
                _sameAmount(a.bonus, a.bonusCurrency, b.bonus, b.bonusCurrency)
          : _sameAmount(a.amount, a.currency, b.amount, b.currency));

  static bool _sameAmount(
    String a,
    String aCurrency,
    String b,
    String bCurrency,
  ) {
    final aCents = AmountInput.toCents(a);
    final bCents = AmountInput.toCents(b);
    if (aCents == null && bCents == null) return a.trim() == b.trim();
    return aCents == bCents && aCurrency == bCurrency;
  }
}
