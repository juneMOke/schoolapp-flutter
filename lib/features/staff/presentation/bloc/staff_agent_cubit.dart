import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_contract.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_contract_draft.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_creation_draft.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member_draft.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_contract_change.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_contract_timeline.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_contract_validator.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_draft_rebase.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_draft_validator.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_ports.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_rights.dart';

part 'staff_agent_draft_steps.dart';
part 'staff_agent_saving.dart';
part 'staff_agent_state.dart';

/// La page d'un agent : création en étapes, consultation, modification.
///
/// Une saisie réussit **localement** d'abord : la fiche et son contrat sont
/// écrits sur la tablette et mis en file ; le serveur répondra plus tard.
class StaffAgentCubit extends Cubit<StaffAgentState>
    with _StaffAgentDraftSteps, _StaffAgentSaving {
  @override
  final StaffAgentPorts _ports;

  /// Les autres agents du fichier, pour l'avertissement de doublon.
  @override
  final List<StaffMember> _others;
  @override
  final String _today;

  /// La fiche telle qu'ouverte : une création n'est entamée que si la saisie
  /// s'en écarte (elle peut naître préremplie par la recherche).
  @override
  final StaffMemberDraft _openingDraft;

  /// Ce qui doit suivre la fiche avant que la page ne se dise enregistrée :
  /// les pièces prises pendant la création.
  @override
  final Future<void> Function(String staffMemberId)? _afterWrite;

  /// La fiche en création fait place à une autre : ce qui l'accompagnait hors
  /// de ce cubit (ses pièces photographiées) ne doit pas la suivre.
  @override
  final void Function()? _onSheetReplaced;

  void Function()? _unwatch;

  StaffAgentCubit({
    required StaffAgentPorts ports,
    required List<StaffMember> others,
    required String today,
    required StaffMemberDraft draft,
    StaffAgentRights rights = StaffAgentRights.all,
    StaffMember? member,
    Future<void> Function(String staffMemberId)? afterWrite,
    void Function()? onSheetReplaced,
  }) : _ports = ports,
       _others = others,
       _today = today,
       _openingDraft = draft,
       _afterWrite = afterWrite,
       _onSheetReplaced = onSheetReplaced,
       super(
         StaffAgentState(
           mode: member == null ? StaffAgentMode.create : StaffAgentMode.view,
           rights: rights,
           draft: draft,
           member: member,
           reached: member == null ? 0 : StaffAgentState.stepCount - 1,
           contract: member == null && rights.payWrite
               ? const StaffContractDraft()
               : null,
           validation: StaffDraftValidator.validate(
             draft,
             today: today,
             others: others,
           ),
         ),
       ) {
    _unwatch = ports.source.watch(() => unawaited(refresh()));
  }

  /// Première lecture : les contrats d'un agent, ou le brouillon d'une
  /// création restée en plan.
  Future<void> start() async {
    final member = state.member;
    if (member == null) return _restoreDraft();
    await _reloadContracts(member.id);
  }

  void updateDraft(StaffMemberDraft Function(StaffMemberDraft) change) {
    if (!state.isProfileEditable || state.saving) return;
    var draft = change(state.draft);
    // Les matières n'appartiennent qu'à un enseignant : le quitter les efface,
    // sinon elles reviendraient sans avoir été revues.
    if (!draft.isTeacher && draft.branches.isNotEmpty) {
      draft = draft.copyWith(branches: const []);
    }
    var contract = state.contract;
    if (state.isCreating &&
        contract != null &&
        contract.effectiveFrom == state.draft.entryDate) {
      contract = contract.copyWith(effectiveFrom: () => draft.entryDate);
    }
    emit(
      state.copyWith(
        draft: draft,
        validation: _validate(draft),
        contract: () => contract,
      ),
    );
    _keepDraft();
  }

  void updateContract(StaffContractDraft Function(StaffContractDraft) change) {
    final contract = state.contract;
    if (contract == null || state.saving) return;
    final changed = change(contract);
    final followed = state.isCreating
        ? changed
        : StaffContractChanges.follow(
            before: contract,
            after: changed,
            opening: state.openingContract,
            contracts: state.contracts,
          );
    emit(state.copyWith(contract: () => followed));
    _keepDraft();
  }

  /// En création, on n'atteint une étape qu'après avoir validé la précédente ;
  /// ailleurs, les sections sont libres.
  void goTo(int step) {
    if (step < 0 || step >= StaffAgentState.stepCount) return;
    if (state.isCreating && step > state.reached) return;
    emit(state.copyWith(step: step));
    _keepDraft();
  }

  void previous() => goTo(state.step - 1);

  /// « Suivant » d'une section, ou « Continuer » d'une étape : l'étape est
  /// alors tentée, et on y reste tant qu'elle a des erreurs.
  void next() {
    if (!state.isCreating) return goTo(state.step + 1);
    final tried = {...state.tried, state.step};
    if (state.stepHasErrors(state.step)) {
      emit(state.copyWith(tried: tried));
      return;
    }
    final step = (state.step + 1).clamp(0, StaffAgentState.stepCount - 1);
    emit(
      state.copyWith(
        tried: tried,
        step: step,
        reached: step > state.reached ? step : state.reached,
      ),
    );
    _keepDraft();
  }

  Future<void> startEdit() async {
    final member = state.member;
    if (member == null || !state.canEdit || state.isEditable) return;
    // Un contrat ne se corrige que lu : ouvert sur une saisie vierge, il
    // semblerait effacé.
    if (member.contracts.isNotEmpty && state.contracts.isEmpty) {
      await _reloadContracts(member.id);
      if (isClosed || state.isEditable) return;
    }
    final canWriteContract =
        state.rights.canWriteContract(
          hasContract: member.contracts.isNotEmpty,
        ) &&
        (member.contracts.isEmpty || state.contracts.isNotEmpty);
    final opening = StaffContractChanges.openingOf(state.contracts, _today);
    final draft = StaffMemberDraft.of(member);
    emit(
      state.copyWith(
        mode: StaffAgentMode.edit,
        draft: draft,
        validation: _validate(draft),
        tried: const {},
        contract: () => canWriteContract ? opening : null,
        openingContract: opening,
      ),
    );
  }

  /// Abandonne les changements.
  void cancelEdit() {
    final member = state.member;
    if (member == null || state.saving) return;
    final draft = StaffMemberDraft.of(member);
    emit(
      state.copyWith(
        mode: StaffAgentMode.view,
        draft: draft,
        validation: _validate(draft),
        tried: const {},
        contract: () => null,
        draftStatus: StaffDraftStatus.none,
      ),
    );
    unawaited(forgetContractDraft());
    unawaited(refresh());
  }

  /// Quelque chose serait-il perdu en partant ?
  bool get hasChanges => switch (state.mode) {
    StaffAgentMode.view => false,
    StaffAgentMode.create => _creationStarted,
    StaffAgentMode.edit =>
      state.draft != StaffMemberDraft.of(state.member!) ||
          (state.contract != null && state.contract != state.openingContract),
  };

  /// Relit la fiche et ses contrats : un accusé ou une descente les a changés.
  /// Sans effet en saisie, pour ne pas écraser ce qui est tapé.
  Future<void> refresh() async {
    final member = state.member;
    if (member == null || state.mode != StaffAgentMode.view || state.saving) {
      return;
    }
    await _reloadMember(member.id);
    await _reloadContracts(member.id);
  }

  @override
  Future<void> close() async {
    _unwatch?.call();
    final kept = _ports.drafts.flush();
    await super.close();
    await kept;
  }
}
