part of 'staff_agent_cubit.dart';

/// Le brouillon d'une création : repris, proposé, gardé ou oublié.
mixin _StaffAgentDraftSteps on Cubit<StaffAgentState> {
  StaffAgentPorts get _ports;
  StaffMemberDraft get _openingDraft;
  List<StaffMember> get _others;
  String get _today;
  void Function()? get _onSheetReplaced;

  /// Le brouillon trouvé à l'ouverture, tant qu'il attend une réponse.
  StaffCreationDraft? _offered;

  /// Le brouillon repris, tel qu'il a été repris.
  StaffCreationDraft? _restored;

  /// Une création abandonnée ou enregistrée n'écrit plus de brouillon.
  bool _draftClosed = false;

  /// La fiche est écrite, son contrat pas encore : le brouillon reste, il est
  /// seul à porter ce contrat si l'application s'arrête.
  bool _holdsContract = false;

  bool get _creationStarted =>
      state.draft != _openingDraft ||
      (state.contract != null && state.contract != const StaffContractDraft());

  StaffDraftValidation _validate(StaffMemberDraft draft) =>
      StaffDraftValidator.validate(draft, today: _today, others: _others);

  /// Une page ouverte vierge reprend le brouillon d'elle-même ; préremplie par
  /// une recherche, ou déjà entamée, elle le propose — quelqu'un d'autre est
  /// peut-être en train d'être saisi.
  Future<void> _restoreDraft() async {
    final kept = await _ports.drafts.load();
    if (kept == null || isClosed || !state.isCreating || _draftClosed) return;
    // La fiche a été écrite, et l'application s'est arrêtée avant d'oublier
    // son brouillon : le reprendre créerait l'agent deux fois. Seul son
    // contrat peut encore manquer.
    if (_writtenOf(kept) != null && !_missesContract(kept)) {
      await _ports.drafts.clear();
      return;
    }
    final blank =
        _openingDraft.lastName.isEmpty && _openingDraft.firstName.isEmpty;
    if (blank && !_creationStarted) return _apply(kept);
    _offered = kept;
    emit(state.copyWith(draftStatus: StaffDraftStatus.offered));
  }

  /// L'agent de ce brouillon, si sa fiche est déjà au fichier.
  StaffMember? _writtenOf(StaffCreationDraft kept) =>
      _others.where((other) => other.id == kept.member.id).firstOrNull;

  bool _missesContract(StaffCreationDraft kept) =>
      kept.contract?.kind != null &&
      (_writtenOf(kept)?.contracts.isEmpty ?? false) &&
      state.rights.canWriteContract(hasContract: false);

  void _apply(StaffCreationDraft kept) {
    _offered = null;
    _onSheetReplaced?.call();
    final written = _writtenOf(kept);
    if (written != null) return _resumeContract(written, kept);
    final step = kept.step.clamp(0, StaffAgentState.stepCount - 1);
    final contract = state.rights.payWrite
        ? kept.contract ?? const StaffContractDraft()
        : null;
    _restored = StaffCreationDraft(member: kept.member, contract: contract);
    emit(
      state.copyWith(
        draft: kept.member,
        validation: _validate(kept.member),
        contract: () => contract,
        step: step,
        reached: step,
        tried: const {},
        draftStatus: StaffDraftStatus.restored,
      ),
    );
  }

  /// La fiche existe, son contrat est resté dans le brouillon : la page passe
  /// à sa modification, contrat saisi, prête à être enregistrée.
  void _resumeContract(StaffMember written, StaffCreationDraft kept) {
    _draftClosed = true;
    _holdsContract = true;
    final draft = StaffMemberDraft.of(written);
    emit(
      state.copyWith(
        mode: StaffAgentMode.edit,
        member: written,
        draft: draft,
        validation: _validate(draft),
        contract: () => kept.contract,
        openingContract: const StaffContractDraft(),
        step: StaffAgentState.jobStep,
        reached: StaffAgentState.stepCount - 1,
        tried: const {},
        draftStatus: StaffDraftStatus.restored,
      ),
    );
  }

  /// Le contrat gardé dans le brouillon est écrit, ou abandonné.
  Future<void> forgetContractDraft() async {
    if (!_holdsContract) return;
    _holdsContract = false;
    await _ports.drafts.clear();
  }

  /// « Reprendre » le brouillon proposé.
  void resumeDraft() {
    final kept = _offered;
    if (kept != null && !state.saving) _apply(kept);
  }

  /// La saisie s'écarte-t-elle du brouillon repris ? « Recommencer » perdrait
  /// alors plus que lui.
  bool get changedSinceDraft =>
      state.draftStatus == StaffDraftStatus.restored &&
      (state.draft != _restored?.member ||
          state.contract != _restored?.contract);

  /// « Recommencer » : le brouillon est oublié, la fiche redevient neuve. S'il
  /// n'était que proposé, la saisie en cours reste telle quelle.
  Future<void> discardDraft() async {
    if (state.saving) return;
    final wasOffered = _offered != null;
    _offered = null;
    if (!wasOffered) _onSheetReplaced?.call();
    emit(
      wasOffered
          ? state.copyWith(draftStatus: StaffDraftStatus.none)
          : state.copyWith(
              draft: _openingDraft,
              validation: _validate(_openingDraft),
              contract: () =>
                  state.rights.payWrite ? const StaffContractDraft() : null,
              step: 0,
              reached: 0,
              tried: const {},
              draftStatus: StaffDraftStatus.none,
            ),
    );
    await _ports.drafts.clear();
    _keepDraft();
  }

  /// Écrit le brouillon un instant après le dernier geste. Tant qu'un autre
  /// attend une réponse, il n'est pas écrasé en silence.
  void _keepDraft() {
    if (!state.isCreating || _draftClosed || _offered != null) return;
    if (!_creationStarted) return;
    _ports.drafts.schedule(_currentDraft);
  }

  StaffCreationDraft get _currentDraft => StaffCreationDraft(
    member: state.draft,
    contract: state.contract,
    step: state.step,
  );

  /// « Garder le brouillon » : il remplace celui qui attendait, s'il y en
  /// avait un.
  Future<void> keepDraftAndLeave() async {
    _draftClosed = true;
    _ports.drafts.schedule(_currentDraft);
    await _ports.drafts.flush();
  }

  /// « Abandonner » : rien ne reste, sauf un brouillon qui était seulement
  /// proposé — il n'a pas été abandonné, lui.
  Future<void> abandonCreation() async {
    _draftClosed = true;
    if (_offered == null) await _ports.drafts.clear();
  }
}
