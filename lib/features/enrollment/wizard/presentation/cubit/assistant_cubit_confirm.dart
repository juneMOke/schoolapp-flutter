part of 'assistant_cubit.dart';

/// R14, R15 : confirmer l'inscription, puis attendre le matricule.
mixin _AssistantConfirmFlow on Cubit<AssistantState>, _AssistantReturningFlow {
  DateTime Function() get _now;
  Duration get _ackWait;
  Duration get _ackPoll;

  /// Rend `false` quand une étape obligatoire manque : on y est ramené.
  Future<bool> confirm() async {
    if (state.phase != AssistantPhase.editing) return false;
    final blocking = AssistantValidation.firstBlockingScreen(
      state.form,
      guardiansValid: state.guardiansValid,
    );
    if (blocking != null) {
      emit(
        state.copyWith(
          current: blocking,
          issues: AssistantValidation.issuesOfScreen(
            blocking,
            state.form,
            guardiansValid: state.guardiansValid,
          ),
          attempt: state.attempt + 1,
          blockedByConfirm: true,
        ),
      );
      return false;
    }
    emit(
      state.copyWith(phase: AssistantPhase.confirming, confirmFailed: false),
    );
    await flush();
    if (isClosed) return false;
    if (state.saveFailed) {
      emit(state.copyWith(phase: AssistantPhase.editing, confirmFailed: true));
      return false;
    }
    final result = await _repository.finalizeDraft(
      enrollmentId: state.enrollmentId,
    );
    if (isClosed) return false;
    // Un élève rattaché a déjà son matricule : rien à attendre. Celui de
    // l'année suit la classe demandée, il se relit une fois confirmé.
    final attached = state.returning.attached;
    final kept = result.isRight() && attached?.matricule != null
        ? await _keptMatricule(attached!)
        : null;
    if (isClosed) return false;
    return result.fold(
      (_) {
        emit(
          state.copyWith(phase: AssistantPhase.editing, confirmFailed: true),
        );
        return false;
      },
      (_) {
        emit(
          state.copyWith(
            phase: AssistantPhase.confirmed,
            passed: {for (var i = 0; i < AssistantScreen.values.length; i++) i},
            matriculeStatus: kept != null
                ? MatriculeStatus.assigned
                : MatriculeStatus.waiting,
            matricule: kept,
          ),
        );
        if (kept == null) unawaited(_awaitAck());
        if (state.returning.attached?.path == ReturnPath.reactivate) {
          unawaited(_reactivateAfterConfirm());
        }
        return true;
      },
    );
  }

  Future<String?> _keptMatricule(AssistantAttachment attached) async {
    final read = await _repository.getDetail(state.enrollmentId);
    return read.fold((_) => null, (d) => d.displayMatricule) ??
        attached.shownMatricule;
  }

  Timer? _ackWatch;

  /// En ligne, l'écran de fin attend l'accusé ~8 s pour le vrai matricule ;
  /// au-delà ou hors ligne : « attribué à la synchronisation ».
  ///
  /// L'attente ne s'arrête pas là : un envoi lent, ou un réseau qui revient,
  /// apporte le matricule pendant que l'écran est encore ouvert, et
  /// « Imprimer la fiche » doit alors s'activer sans qu'on le quitte.
  Future<void> _awaitAck() async {
    if (await _isOnline()) {
      final deadline = _now().add(_ackWait);
      while (!isClosed && _now().isBefore(deadline)) {
        await Future<void>.delayed(_ackPoll);
        if (isClosed || await _readMatricule()) return;
      }
    }
    if (isClosed) return;
    emit(state.copyWith(matriculeStatus: MatriculeStatus.atSync));
    var reading = false;
    _ackWatch = Timer.periodic(_ackPoll * 4, (timer) async {
      if (reading) return;
      reading = true;
      try {
        if (await _readMatricule()) timer.cancel();
      } finally {
        // Une lecture en échec n'arrête pas l'attente : la suivante repart.
        reading = false;
      }
    });
  }

  /// Relit le dossier local ; `true` dès que le serveur l'a accusé avec son
  /// matricule (l'état le porte alors).
  Future<bool> _readMatricule() async {
    final read = await _repository.getDetail(state.enrollmentId);
    if (isClosed) return true;
    final matricule = read.fold(
      (_) => null,
      (d) => d.student.syncState == SyncState.synced && d.student.hasMatricule
          ? d.displayMatricule
          : null,
    );
    if (matricule == null) return false;
    emit(
      state.copyWith(
        matriculeStatus: MatriculeStatus.assigned,
        matricule: matricule,
      ),
    );
    return true;
  }
}
