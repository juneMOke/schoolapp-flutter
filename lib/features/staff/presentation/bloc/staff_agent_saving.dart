part of 'staff_agent_cubit.dart';

/// Écrit la fiche, puis son contrat — dans cet ordre, le second attend l'envoi
/// de la première.
mixin _StaffAgentSaving on Cubit<StaffAgentState>, _StaffAgentDraftSteps {
  Future<void> Function(String staffMemberId)? get _afterWrite;

  /// Enregistre. Toutes les étapes sont jugées ; s'il reste une erreur, on
  /// saute à la première étape fautive et rien n'est écrit.
  Future<bool> save() async {
    if (!state.isEditable || state.saving) return false;
    final steps = List.generate(StaffAgentState.stepCount, (i) => i);
    final invalid = steps.where(state.stepHasErrors).firstOrNull;
    if (invalid != null) {
      emit(state.copyWith(tried: steps.toSet(), step: invalid));
      return false;
    }
    final change = state.contractChange;
    final writesProfile = state.writesProfile;
    if (!writesProfile && change is NoStaffContractChange) {
      await forgetContractDraft();
      return _finish(state.member!.id, StaffAgentNotice.unchanged);
    }
    final creating = state.isCreating;
    emit(state.copyWith(saving: true));
    if (creating) await _secureDraft();
    var memberId = state.draft.id;
    if (writesProfile) {
      final written = await _ports.saveMember(await _draftToWrite());
      if (isClosed) return false;
      final failure = written.fold((f) => f, (_) => null);
      if (failure != null) {
        emit(
          state.copyWith(
            saving: false,
            notice: StaffAgentNotice.saveFailed,
            failure: failure,
          ),
        );
        return false;
      }
      memberId = written.getOrElse(() => memberId);
    }
    if (creating) {
      _draftClosed = true;
      _holdsContract = _offered == null;
    }
    final contractFailure = await _writeContract(memberId, change);
    if (contractFailure == null) await forgetContractDraft();
    if (creating) await _afterWrite?.call(memberId);
    if (isClosed) return contractFailure == null;
    if (contractFailure != null) {
      return _keepContract(memberId, contractFailure);
    }
    return _finish(
      memberId,
      creating ? StaffAgentNotice.created : StaffAgentNotice.updated,
    );
  }

  /// Ce qui est à l'écran est aussi dans le brouillon avant d'écrire : si
  /// l'application s'arrête entre la fiche et le contrat, il le porte seul.
  Future<void> _secureDraft() async {
    if (_offered != null) return;
    _ports.drafts.schedule(_currentDraft);
    await _ports.drafts.flush();
  }

  /// La fiche à écrire : relue, avec ce qui a été changé ici — un autre poste
  /// l'a peut-être corrigée depuis.
  Future<StaffMemberDraft> _draftToWrite() async {
    final opened = state.member;
    final mine = state.draft;
    if (opened == null) return mine;
    final loaded = await _ports.loadMember(opened.id);
    return loaded.fold(
      (_) => mine,
      (fresh) => StaffDraftRebase.onto(
        StaffMemberDraft.of(fresh),
        opening: StaffMemberDraft.of(opened),
        mine: mine,
      ),
    );
  }

  Future<Failure?> _writeContract(
    String memberId,
    StaffContractChange change,
  ) async {
    final contract = state.contract;
    if (contract == null) return null;
    final written = switch (change) {
      NoStaffContractChange() => const Right<Failure, Unit>(unit),
      NewStaffContractPeriod() => await _ports.addContract(memberId, contract),
      CorrectStaffContractPeriod(:final original) =>
        await _ports.correctContract(
          original,
          reason: contract.reason,
          replacement: contract,
        ),
    };
    return written.fold((failure) => failure, (_) => null);
  }

  Future<bool> _finish(String memberId, StaffAgentNotice notice) async {
    final loaded = await _ports.loadMember(memberId);
    if (isClosed) return true;
    final member = loaded.fold((_) => state.member, (fresh) => fresh);
    final draft = member == null ? state.draft : StaffMemberDraft.of(member);
    // Une fiche écrite mais illisible à la relecture ne se renvoie pas : la
    // page se rouvrirait en création, et en ferait une seconde.
    emit(
      state.copyWith(
        mode: StaffAgentMode.view,
        member: member ?? _writtenMember(memberId),
        draft: draft,
        saving: false,
        tried: const {},
        reached: StaffAgentState.stepCount - 1,
        contract: () => null,
        draftStatus: StaffDraftStatus.none,
        notice: notice,
      ),
    );
    await _reloadContracts(memberId);
    return true;
  }

  /// La fiche est là, son contrat non : la page passe en modification avec la
  /// saisie du contrat, prête à être renvoyée seule.
  Future<bool> _keepContract(String memberId, Failure failure) async {
    final loaded = await _ports.loadMember(memberId);
    if (isClosed) return false;
    final member = loaded.fold(
      (_) => state.member ?? _writtenMember(memberId),
      (fresh) => fresh,
    );
    emit(
      state.copyWith(
        mode: StaffAgentMode.edit,
        member: member,
        draft: StaffMemberDraft.of(member),
        saving: false,
        step: StaffAgentState.jobStep,
        reached: StaffAgentState.stepCount - 1,
        openingContract: state.isCreating
            ? const StaffContractDraft()
            : state.openingContract,
        draftStatus: StaffDraftStatus.none,
        notice: StaffAgentNotice.contractFailed,
        failure: failure,
      ),
    );
    return false;
  }

  StaffMember _writtenMember(String id) => StaffMember(
    id: id,
    lastName: state.draft.lastName,
    middleName: state.draft.middleName,
    firstName: state.draft.firstName,
    category: state.draft.category,
    jobTitle: state.draft.jobTitle,
    entryDate: state.draft.entryDate,
    syncState: RecordSyncState.pending,
  );

  /// « Annuler cette période » : elle sort du calcul, sans remplaçante.
  Future<bool> cancelContract(StaffContract original) =>
      _contractGesture(() => _ports.correctContract(original, reason: ''));

  /// « Réessayer » une pose refusée.
  Future<bool> retryContract(StaffContract contract) =>
      _contractGesture(() => _ports.retryContract(contract.id));

  Future<bool> _contractGesture(
    Future<Either<Failure, Unit>> Function() write,
  ) async {
    final member = state.member;
    if (member == null || state.saving) return false;
    emit(state.copyWith(saving: true));
    final failure = (await write()).fold((f) => f, (_) => null);
    if (isClosed) return false;
    emit(
      state.copyWith(
        saving: false,
        notice: failure == null
            ? StaffAgentNotice.contractSaved
            : StaffAgentNotice.contractFailed,
        failure: failure,
      ),
    );
    await _reloadMember(member.id);
    await _reloadContracts(member.id);
    return failure == null;
  }

  /// « Réessayer » une fiche refusée : elle repart telle quelle, avec une
  /// horloge neuve.
  Future<bool> retryMember() async {
    final member = state.member;
    if (member == null || state.saving || state.isEditable) return false;
    emit(state.copyWith(saving: true));
    final written = await _ports.saveMember(StaffMemberDraft.of(member));
    if (isClosed) return false;
    final failure = written.fold((f) => f, (_) => null);
    if (failure != null) {
      emit(
        state.copyWith(
          saving: false,
          notice: StaffAgentNotice.saveFailed,
          failure: failure,
        ),
      );
      return false;
    }
    final id = written.getOrElse(() => member.id);
    emit(state.copyWith(saving: false));
    await _reloadMember(id);
    await _reloadContracts(id);
    return true;
  }

  Future<void> _reloadMember(String id) async {
    final loaded = await _ports.loadMember(id);
    if (isClosed || state.mode != StaffAgentMode.view) return;
    loaded.fold((_) {}, (fresh) {
      final draft = StaffMemberDraft.of(fresh);
      emit(
        state.copyWith(
          member: fresh,
          draft: draft,
          validation: _validate(draft),
        ),
      );
    });
  }

  /// Un échec de lecture laisse les montants cachés : la frise, portée par la
  /// fiche, reste lisible.
  Future<void> _reloadContracts(String id) async {
    if (!state.rights.payRead) return;
    final loaded = await _ports.loadContracts(id);
    if (isClosed || state.isEditable) return;
    emit(state.copyWith(contracts: loaded.getOrElse(() => const [])));
  }

  /// La saisie d'un changement de contrat part de celui en vigueur, à compter
  /// d'aujourd'hui.
  StaffContractDraft _openingContractOf(List<StaffContract> contracts) {
    final current = StaffContractChanges.currentAt(contracts, _today);
    if (current == null) return StaffContractDraft(effectiveFrom: _today);
    return StaffContractDraft.of(
      current,
      amountText: AmountInput.fromCents,
    ).copyWith(
      effectiveFrom: () => _today,
      // Un contrat déjà fini ne lègue pas sa fin à celui qui le suit.
      endsOn: (current.endsOn ?? _today).compareTo(_today) < 0
          ? () => null
          : null,
    );
  }
}
