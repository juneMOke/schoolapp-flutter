part of 'assistant_cubit.dart';

/// R5 (REI-05) : l'élève désactivé qui revient. La sonde en ligne propose
/// sa fiche dès nom + post-nom ; « Rattacher à son dossier » reprend son
/// dossier au lieu d'en créer un second, « Ce n'est pas le même élève »
/// l'écarte. Uniquement en première inscription neuve (pas en reprise).
mixin _AssistantReturningFlow on Cubit<AssistantState> {
  AssistantReturningPort? get _returningPort;
  EnrollmentOfflineRepository get _repository;
  Future<bool> Function() get _isOnline;
  Duration get _debounce;

  /// Faux en reprise d'un brouillon : la sonde ne tourne pas.
  bool _probeAllowed = false;
  Timer? _probeTimer;

  /// L'identité interrogée en dernier : une réponse pour d'autres noms est
  /// ignorée.
  String? _probedKey;

  /// REACTIVATE : la cible du geste de réactivation, à la confirmation.
  SuspensionTarget? _reactivationTarget;

  Future<void> flush();
  Future<void> confirmNotDuplicate();
  Future<void> guardiansSaved();
  void _cancelSave();

  static String _keyOf(AssistantIdentity id) => [
    id.lastName,
    id.surname,
    id.firstName,
  ].map((p) => p.trim().toLowerCase()).join('|');

  /// Après une frappe d'identité : la sonde repart, différée.
  void _identityEdited() {
    if (!_canProbe) return;
    _probeTimer?.cancel();
    _probeTimer = Timer(_debounce, () => unawaited(_probe()));
  }

  bool get _canProbe =>
      _probeAllowed &&
      _returningPort != null &&
      state.returning.attached == null &&
      state.form.identity.hasNames;

  Future<void> _probe() async {
    _probeTimer = null;
    if (!_canProbe) return;
    final id = state.form.identity;
    final key = _keyOf(id);
    if (key == _probedKey && state.returning.probe != ReturningProbe.idle) {
      return;
    }
    _probedKey = key;
    if (!await _isOnline()) {
      if (!isClosed && _probedKey == key) _setProbe(ReturningProbe.unavailable);
      return;
    }
    final result = await _returningPort!.find(
      lastName: id.lastName,
      surname: id.surname,
      firstName: id.firstName,
    );
    if (isClosed || _probedKey != key || state.returning.attached != null) {
      return;
    }
    result.fold((_) => _setProbe(ReturningProbe.unavailable), (found) {
      final dismissed = state.returning.dismissed;
      final candidate = found
          .where((c) => !dismissed.contains(c.studentId))
          .firstOrNull;
      emit(
        state.copyWith(
          returning: state.returning.copyWith(
            probe: ReturningProbe.answered,
            candidate: () => candidate,
            failure: () => null,
          ),
        ),
      );
    });
  }

  void _setProbe(ReturningProbe probe) => emit(
    state.copyWith(
      returning: state.returning.copyWith(probe: probe, candidate: () => null),
    ),
  );

  /// « Continuer » sur l'Identité : la sonde différée part tout de suite.
  /// Rend `true` quand l'encadré attend une réponse.
  Future<bool> settleReturning() async {
    if (_probeTimer != null) {
      _probeTimer!.cancel();
      await _probe();
    } else if (_canProbe && _keyOf(state.form.identity) != _probedKey) {
      await _probe();
    }
    return state.returning.pending;
  }

  /// I5 : « Ce n'est pas le même élève ». Comme dans la fenêtre des
  /// doublons, le geste est retenu sur le brouillon (contrat §4c).
  void dismissReturning() {
    final c = state.returning.candidate;
    if (c == null) return;
    unawaited(confirmNotDuplicate());
    emit(
      state.copyWith(
        returning: state.returning.copyWith(
          dismissed: {...state.returning.dismissed, c.studentId},
          candidate: () => null,
          failure: () => null,
        ),
      ),
    );
  }

  /// I5 : « Rattacher à son dossier ».
  Future<void> attachReturning() async {
    final c = state.returning.candidate;
    final port = _returningPort;
    final yearId = state.academicYearId;
    if (c == null || port == null || yearId == null || state.returning.busy) {
      return;
    }
    emit(state.copyWith(returning: state.returning.copyWith(busy: true)));
    _cancelSave();
    _probeTimer?.cancel();
    switch (c.path) {
      case ReturnPath.reactivate:
        await _attachReactivate(c, port, yearId);
      case ReturnPath.reenroll:
        await _attachReenroll(c, port);
    }
  }

  void _attachFailed(AttachFailure failure) => emit(
    state.copyWith(
      returning: state.returning.copyWith(busy: false, failure: () => failure),
    ),
  );

  /// REACTIVATE : son inscription de l'année (même id, contrat §2.2) est
  /// reprise telle quelle — identité, classe figée, tuteurs ; le brouillon
  /// neuf est abandonné, puis le dossier se rouvre à la première écriture.
  Future<void> _attachReactivate(
    ReturningCandidate c,
    AssistantReturningPort port,
    String yearId,
  ) async {
    await flush();
    if (isClosed) return;
    final targetResult = await port.targetOf(
      studentId: c.studentId,
      academicYearId: yearId,
    );
    final target = targetResult.fold((_) => null, (t) => t);
    if (target == null) {
      return _attachFailed(
        targetResult.isLeft()
            ? AttachFailure.failed
            : AttachFailure.notOnTablet,
      );
    }
    final detailResult = await _repository.getDetail(target.enrollmentId);
    if (isClosed) return;
    final detail = detailResult.fold((_) => null, (d) => d);
    if (detail == null) return _attachFailed(AttachFailure.failed);
    final draftEnrollment = state.enrollmentId;
    final draftStudent = state.studentId;
    final form = AssistantFormMapper.formOf(detail, fallbackYearId: yearId);
    _reactivationTarget = target;
    emit(
      state.copyWith(
        enrollmentId: target.enrollmentId,
        studentId: target.studentId,
        form: form.copyWith(
          identity: form.identity.copyWith(formerStudent: true),
        ),
        guardians: detail.parents,
        returning: state.returning.copyWith(
          busy: false,
          candidate: () => null,
          failure: () => null,
          attached: () => AssistantAttachment(
            path: ReturnPath.reactivate,
            studentId: target.studentId,
            displayName: c.displayName,
            matricule:
                detail.student.matriculationNumber ?? c.matriculationNumber,
            shownMatricule: detail.displayMatricule,
            enrollmentType: detail.enrollment.enrollmentType.apiValue,
            enrollmentDate: detail.enrollment.enrollmentDate,
          ),
        ),
      ),
    );
    final dropped = await port.discard(
      enrollmentId: draftEnrollment,
      studentId: draftStudent,
      attachedStudentId: target.studentId,
    );
    if (isClosed) return;
    _noteDropped(dropped);
    await flush();
  }

  /// REENROLL : le même élève (id, matricule), une inscription neuve de
  /// l'année en `RE_ENROLLMENT` ; la classe reste à choisir (R9).
  Future<void> _attachReenroll(
    ReturningCandidate c,
    AssistantReturningPort port,
  ) async {
    final draftStudent = state.studentId;
    final typed = state.form.identity;
    final first = c.firstName?.trim() ?? '';
    emit(
      state.copyWith(
        studentId: c.studentId,
        form: state.form.copyWith(
          identity: typed.copyWith(
            lastName: c.lastName,
            surname: c.surname,
            firstName: first.isEmpty ? typed.firstName : first,
            dateOfBirth: () => c.dateOfBirth ?? typed.dateOfBirth,
            gender: () => c.gender ?? typed.gender,
            formerStudent: true,
          ),
        ),
        returning: state.returning.copyWith(
          busy: false,
          candidate: () => null,
          failure: () => null,
          attached: () => AssistantAttachment(
            path: ReturnPath.reenroll,
            studentId: c.studentId,
            displayName: c.displayName,
            matricule: c.matriculationNumber,
            enrollmentType: EnrollmentType.reEnrollment.apiValue,
          ),
        ),
      ),
    );
    // Le brouillon passe d'abord à l'élève existant, puis l'élève provisoire
    // part : l'inverse laisserait une inscription sans élève.
    await flush();
    if (isClosed || state.saveFailed) return;
    await _discardProvisional(port, draftStudent, c.studentId);
  }

  /// REENROLL et « Déjà chez nous » : l'élève provisoire part une fois le
  /// brouillon passé au dossier ; ses tuteurs ont pu le suivre, on relit.
  Future<void> _discardProvisional(
    AssistantReturningPort port,
    String draftStudent,
    String attachedStudent,
  ) async {
    final dropped = await port.discard(
      studentId: draftStudent,
      attachedStudentId: attachedStudent,
    );
    if (isClosed) return;
    _noteDropped(dropped);
    await guardiansSaved();
  }

  void _noteDropped(bool dropped) {
    final attached = state.returning.attached;
    if (!dropped || attached == null) return;
    emit(
      state.copyWith(
        returning: state.returning.copyWith(
          attached: () => attached.withFilesDropped(),
        ),
      ),
    );
  }

  /// Reprise d'un brouillon : un dossier rattaché se reconnaît à ce qu'il
  /// porte (une désactivation ouverte, ou le type `RE_ENROLLMENT`).
  Future<AssistantAttachment?> _attachmentOnResume(
    LocalEnrollmentDetail detail,
  ) async {
    final port = _returningPort;
    if (port == null) return null;
    final name = [
      detail.student.lastName,
      detail.student.surname ?? '',
      detail.student.firstName,
    ].map((p) => p.trim()).where((p) => p.isNotEmpty).join(' ');
    if (detail.enrollment.enrollmentType == EnrollmentType.reEnrollment) {
      return AssistantAttachment(
        path: ReturnPath.reenroll,
        studentId: detail.student.id,
        displayName: name,
        matricule: detail.student.matriculationNumber,
        shownMatricule: detail.displayMatricule,
        enrollmentType: EnrollmentType.reEnrollment.apiValue,
      );
    }
    if (!await port.isSuspended(detail.enrollment.id)) return null;
    _reactivationTarget = SuspensionTarget(
      enrollmentId: detail.enrollment.id,
      studentId: detail.student.id,
      academicYearId: detail.enrollment.academicYearId,
    );
    return AssistantAttachment(
      path: ReturnPath.reactivate,
      studentId: detail.student.id,
      displayName: name,
      matricule: detail.student.matriculationNumber,
      shownMatricule: detail.displayMatricule,
      enrollmentType: detail.enrollment.enrollmentType.apiValue,
      enrollmentDate: detail.enrollment.enrollmentDate,
    );
  }

  /// Après la confirmation : le geste de réactivation (même journal que la
  /// v1, idempotent sur son id). Un échec local n'efface rien : le dossier
  /// est confirmé, la réactivation se refait depuis son dossier.
  Future<void> _reactivateAfterConfirm() async {
    final target = _reactivationTarget;
    final port = _returningPort;
    if (target == null || port == null) return;
    final result = await port.reactivate(target);
    if (isClosed) return;
    result.fold(
      (_) => emit(
        state.copyWith(
          returning: state.returning.copyWith(
            failure: () => AttachFailure.failed,
          ),
        ),
      ),
      (_) {},
    );
  }

  /// L'écriture du brouillon, selon le dossier rattaché.
  AssistantDraftTarget _draftTarget() {
    final a = state.returning.attached;
    return AssistantDraftTarget(
      enrollmentId: state.enrollmentId,
      studentId: state.studentId,
      academicYearId:
          state.form.target.academicYearId ?? state.academicYearId ?? '',
      enrollmentType:
          a?.enrollmentType ?? EnrollmentType.newEnrollment.apiValue,
      reopenEnrollmentId: a?.path == ReturnPath.reactivate
          ? state.enrollmentId
          : null,
      matriculationNumber: a?.matricule,
      enrollmentDate: a?.enrollmentDate,
    );
  }
}
