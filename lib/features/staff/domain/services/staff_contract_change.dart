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

/// La période est corrigée : la saisie vise sa date d'effet (sinon deux
/// périodes vivantes commenceraient le même jour), ou n'a changé que la fin du
/// contrat en vigueur.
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

  /// La saisie d'un changement part du contrat en vigueur, à compter de
  /// [today]. Aucun ne court ce jour-là : la date reste à choisir — proposée,
  /// une fiche enregistrée telle quelle semblerait avoir reconduit le contrat.
  static StaffContractDraft openingOf(
    List<StaffContract> contracts,
    String today,
  ) {
    final current = currentAt(contracts, today);
    if (current == null) return StaffContractDraft(effectiveFrom: today);
    final over = (current.endsOn ?? today).compareTo(today) < 0;
    final running = !over && current.effectiveFrom.compareTo(today) <= 0;
    return _draftOf(current).copyWith(
      effectiveFrom: () => running ? today : null,
      // Un contrat déjà fini ne lègue pas sa fin à celui qui le suit.
      endsOn: over ? () => null : null,
    );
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
    final day = opening.effectiveFrom;
    if (day != null && draft.effectiveFrom == day && _samePay(draft, opening)) {
      // Seule la fin a bougé : c'est celle du contrat en vigueur. Une période
      // de plus le laisserait ouvert, et il reprendrait après elle.
      final current = currentAt(contracts, day);
      if (current != null) return CorrectStaffContractPeriod(current);
    }
    final existing = _startingAt(contracts, draft.effectiveFrom);
    if (existing == null) return const NewStaffContractPeriod();
    return _sameTerms(draft, _draftOf(existing))
        ? const NoStaffContractChange()
        : CorrectStaffContractPeriod(existing);
  }

  /// Ce qui part au serveur : une correction garde la date d'effet de la
  /// période qu'elle remplace.
  static StaffContractDraft submitted(
    StaffContractDraft draft,
    StaffContractChange change,
  ) => switch (change) {
    CorrectStaffContractPeriod(:final original) => draft.copyWith(
      effectiveFrom: () => original.effectiveFrom,
    ),
    _ => draft,
  };

  /// La saisie suit la date choisie : viser une période existante montre ses
  /// termes et sa fin à la place de ceux du contrat ouvert, sauf ce qui a déjà
  /// été retouché. Sinon corriger un salaire effacerait la fin de la période.
  static StaffContractDraft follow({
    required StaffContractDraft before,
    required StaffContractDraft after,
    required StaffContractDraft opening,
    required List<StaffContract> contracts,
  }) {
    if (before.effectiveFrom == after.effectiveFrom) return after;
    StaffContractDraft baseAt(String? day) {
      final period = _startingAt(contracts, day);
      return period == null ? opening : _draftOf(period);
    }

    final from = baseAt(before.effectiveFrom);
    final to = baseAt(after.effectiveFrom);
    final terms = _samePay(after, from) ? to : after;
    return terms.copyWith(
      effectiveFrom: () => after.effectiveFrom,
      endsOn: () => after.endsOn == from.endsOn ? to.endsOn : after.endsOn,
      reason: after.reason,
    );
  }

  /// La période qui reprend quand [draft], posé en plus, prend fin : l'agent
  /// serait de nouveau payé sur elle. `null` si rien ne reprend.
  static StaffContract? resumingAfter(
    StaffContractDraft draft,
    List<StaffContract> contracts,
  ) {
    final from = draft.effectiveFrom;
    final end = draft.endsOn;
    if (from == null || end == null) return null;
    StaffContract? resuming;
    for (final contract in live(contracts)) {
      final endsOn = contract.endsOn;
      if (endsOn != null && endsOn.compareTo(end) <= 0) continue;
      if (contract.effectiveFrom.compareTo(end) > 0) continue;
      // Une période posée entre-temps prend déjà la suite.
      if (contract.effectiveFrom.compareTo(from) > 0) return null;
      if (resuming == null ||
          contract.effectiveFrom.compareTo(resuming.effectiveFrom) > 0) {
        resuming = contract;
      }
    }
    return resuming;
  }

  static StaffContract? _startingAt(
    List<StaffContract> contracts,
    String? day,
  ) => live(contracts).where((c) => c.effectiveFrom == day).firstOrNull;

  static StaffContractDraft _draftOf(StaffContract contract) =>
      StaffContractDraft.of(contract, amountText: AmountInput.fromCents);

  /// Les mêmes termes, date d'effet et motif mis à part.
  static bool _sameTerms(StaffContractDraft a, StaffContractDraft b) =>
      a.endsOn == b.endsOn && _samePay(a, b);

  /// Le même statut et la même rémunération. Les montants se
  /// comparent en centimes : « 320 » et « 320,00 » sont le même salaire. Un
  /// champ que le statut n'utilise pas ne compte pas.
  static bool _samePay(StaffContractDraft a, StaffContractDraft b) =>
      a.kind == b.kind &&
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
