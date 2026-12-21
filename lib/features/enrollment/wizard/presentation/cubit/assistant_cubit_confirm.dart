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
    return result.fold(
      (_) {
        emit(
          state.copyWith(phase: AssistantPhase.editing, confirmFailed: true),
        );
        return false;
      },
      (_) {
        // Un élève rattaché garde son matricule : rien à attendre.
        final kept = state.returning.attached?.matricule;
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

  /// En ligne, l'écran de fin attend l'accusé ~8 s pour le vrai matricule ;
  /// au-delà ou hors ligne : « attribué à la synchronisation ».
  Future<void> _awaitAck() async {
    if (!await _isOnline()) {
      if (!isClosed) {
        emit(state.copyWith(matriculeStatus: MatriculeStatus.atSync));
      }
      return;
    }
    final deadline = _now().add(_ackWait);
    while (!isClosed && _now().isBefore(deadline)) {
      await Future<void>.delayed(_ackPoll);
      if (isClosed) return;
      final read = await _repository.getDetail(state.enrollmentId);
      final matricule = read.fold(
        (_) => null,
        (d) => d.student.syncState == SyncState.synced && d.student.hasMatricule
            ? d.student.matriculationNumber
            : null,
      );
      if (matricule != null) {
        if (!isClosed) {
          emit(
            state.copyWith(
              matriculeStatus: MatriculeStatus.assigned,
              matricule: matricule,
            ),
          );
        }
        return;
      }
    }
    if (!isClosed) {
      emit(state.copyWith(matriculeStatus: MatriculeStatus.atSync));
    }
  }
}
