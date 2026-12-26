part of 'staff_agent_cubit.dart';

/// Le brouillon d'une création : repris, proposé, gardé ou oublié.
mixin _StaffAgentDraftSteps on Cubit<StaffAgentState> {
  StaffAgentPorts get _ports;
  StaffMemberDraft get _openingDraft;
  List<StaffMember> get _others;
  String get _today;

  /// Le brouillon trouvé à l'ouverture, tant qu'il attend une réponse.
  StaffCreationDraft? _offered;

  /// Une création abandonnée ou enregistrée n'écrit plus de brouillon.
  bool _draftClosed = false;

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
    // son brouillon : le reprendre créerait l'agent deux fois.
    if (_others.any((other) => other.id == kept.member.id)) {
      await _ports.drafts.clear();
      return;
    }
    final blank =
        _openingDraft.lastName.isEmpty && _openingDraft.firstName.isEmpty;
    if (blank && !_creationStarted) return _apply(kept);
    _offered = kept;
    emit(state.copyWith(draftStatus: StaffDraftStatus.offered));
  }

  void _apply(StaffCreationDraft kept) {
    _offered = null;
    final step = kept.step.clamp(0, StaffAgentState.stepCount - 1);
    emit(
      state.copyWith(
        draft: kept.member,
        validation: _validate(kept.member),
        contract: () => state.rights.payWrite
            ? kept.contract ?? const StaffContractDraft()
            : null,
        step: step,
        reached: step,
        tried: const {},
        draftStatus: StaffDraftStatus.restored,
      ),
    );
  }

  /// « Reprendre » le brouillon proposé.
  void resumeDraft() {
    final kept = _offered;
    if (kept != null) _apply(kept);
  }

  /// « Recommencer » : le brouillon est oublié, la fiche redevient neuve. S'il
  /// n'était que proposé, la saisie en cours reste telle quelle.
  Future<void> discardDraft() async {
    final wasOffered = _offered != null;
    _offered = null;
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
