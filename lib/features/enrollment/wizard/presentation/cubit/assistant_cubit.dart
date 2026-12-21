import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/components/status/save_state_indicator.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/draft_stage.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/enrollment_offline_repository.dart';
import 'package:school_app_flutter/features/enrollment/wizard/data/assistant_draft_writer.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_screen.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_step.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/reenrollment_candidate.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_enrollment_list_item.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/assistant_validation.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/cohort_search.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/level_proposal.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form_mapper.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_launch.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_state.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/enrollment_offline_enums.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_enrollment_detail.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/returning/returning_candidate.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_returning_port.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_returning_state.dart';
import 'package:school_app_flutter/features/enrollment_suspension/domain/entities/suspension_target.dart';
import 'package:school_app_flutter/features/finance/offline/domain/repositories/finance_offline_repository.dart';

part 'assistant_cubit_returning.dart';
part 'assistant_cubit_cohort.dart';

/// L'assistant d'inscription v2 : la saisie, les étapes, le brouillon
/// automatique (R3), la confirmation (R15).
class AssistantCubit extends Cubit<AssistantState>
    with _AssistantReturningFlow, _AssistantCohortFlow {
  @override
  final EnrollmentOfflineRepository _repository;
  final FinanceOfflineRepository _finance;
  final AssistantDraftWriter _writer;
  @override
  final Future<bool> Function() _isOnline;
  @override
  final AssistantReturningPort? _returningPort;
  final Future<int> Function(String currentYearId)? _purgeOldDrafts;
  final DateTime Function() _now;
  @override
  final Duration _debounce;
  final Duration _ackWait;
  final Duration _ackPoll;

  Timer? _saveTimer;
  Future<void>? _inFlight;
  bool _pending = false;

  AssistantCubit({
    required EnrollmentOfflineRepository repository,
    required FinanceOfflineRepository finance,
    required AssistantDraftWriter writer,
    required Future<bool> Function() isOnline,
    AssistantReturningPort? returning,
    Future<int> Function(String currentYearId)? purgeOldDrafts,
    DateTime Function()? now,
    Duration debounce = AppMotion.draftAutosaveDebounce,
    Duration ackWait = const Duration(seconds: 8),
    Duration ackPoll = const Duration(milliseconds: 500),
  }) : _repository = repository,
       _finance = finance,
       _writer = writer,
       _isOnline = isOnline,
       _returningPort = returning,
       _purgeOldDrafts = purgeOldDrafts,
       _now = now ?? DateTime.now,
       _debounce = debounce,
       _ackWait = ackWait,
       _ackPoll = ackPoll,
       super(const AssistantState());

  // ─── Ouverture ────────────────────────────────────────────────────────

  /// R8 : un brouillon rattaché depuis la cohorte N-1 (`RE_ENROLLMENT`,
  /// ancien élève, école de l'an dernier rangée) se relit « Déjà chez
  /// nous ». Le dossier, lui, garde « autre école ».
  static AssistantForm _resumedForm(
    LocalEnrollmentDetail detail,
    String yearId,
    AssistantAttachment? attached,
  ) {
    final form = AssistantFormMapper.formOf(detail, fallbackYearId: yearId);
    final ours =
        attached?.path == ReturnPath.reenroll &&
        detail.enrollment.formerStudent &&
        form.previousYear.schooling == PreviousSchooling.elsewhere;
    return ours
        ? form.copyWith(
            previousYear: form.previousYear.copyWith(
              schooling: PreviousSchooling.ourSchool,
            ),
          )
        : form;
  }

  Future<void> start(AssistantLaunch launch, AssistantYear year) async {
    final structure = [
      for (final b in year.groups)
        LevelGroupOption(group: b.group, levels: b.levels),
    ];
    emit(
      state.copyWith(
        academicYearId: year.id,
        academicYearName: year.name,
        structure: structure,
      ),
    );
    unawaited(_loadTariffs(year.id));
    // V5 : les brouillons d'une année close partent ; un échec n'arrête rien.
    unawaited(_purgeOldDrafts?.call(year.id).catchError((Object _) => 0));
    final resumeId = launch.resumeEnrollmentId;
    if (resumeId == null) {
      final ids = _repository.startDraft();
      emit(
        state.copyWith(
          phase: AssistantPhase.editing,
          enrollmentId: ids.enrollmentId,
          studentId: ids.studentId,
          form: AssistantForm(
            identity: AssistantIdentity(
              lastName: launch.prefillLastName,
              surname: launch.prefillSurname,
              firstName: launch.prefillFirstName,
              nationality: AssistantDefaults.nationality,
            ),
            address: const AssistantAddress(city: AssistantDefaults.city),
            // I12 : « Inscrire un élève dans la même classe ».
            target: AssistantTarget(
              academicYearId: year.id,
              levelGroupId: launch.sameLevelGroupId,
              levelId: launch.sameLevelId,
              manual: launch.sameLevelId != null,
            ),
          ),
        ),
      );
      // Une recherche qui portait déjà nom et post-nom crée le brouillon.
      _probeAllowed = true;
      if (state.form.identity.hasNames) {
        _schedule();
        _identityEdited();
      }
      return;
    }
    final result = await _repository.getDraftDetail(resumeId);
    if (isClosed) return;
    final detail = result.fold((_) => null, (d) => d);
    if (detail == null) {
      emit(state.copyWith(phase: AssistantPhase.loadFailed));
      return;
    }
    final attached = await _attachmentOnResume(detail);
    if (isClosed) return;
    final resumeStep = AssistantScreen.resumeAfter(
      detail.enrollment.draftStage,
    );
    final requested = launch.requestedStep;
    final current = requested != null && requested.index <= resumeStep.index
        ? requested
        : resumeStep;
    emit(
      state.copyWith(
        phase: AssistantPhase.editing,
        enrollmentId: detail.enrollment.id,
        studentId: detail.student.id,
        form: _resumedForm(detail, year.id, attached),
        guardians: detail.parents,
        current: current,
        maxReached: resumeStep.index,
        passed: {for (var i = 0; i < resumeStep.index; i++) i},
        draftExists: true,
        resumed: true,
        saveState: SaveState.saved,
        savedAt: _now(),
        returning: AssistantReturning(attached: attached),
      ),
    );
  }

  Future<void> _loadTariffs(String yearId) async {
    final result = await _finance.getFeeTariffsForYear(yearId);
    if (isClosed) return;
    result.fold(
      (_) => emit(state.copyWith(tariffsFailed: true, tariffs: const [])),
      (tariffs) => emit(state.copyWith(tariffs: tariffs)),
    );
  }

  // ─── Saisie ───────────────────────────────────────────────────────────

  void updateIdentity(AssistantIdentity identity) {
    _edit(state.form.copyWith(identity: identity));
    _identityEdited();
  }

  void updateAddress(AssistantAddress address) =>
      _edit(state.form.copyWith(address: address));

  @override
  void updatePreviousYear(AssistantPreviousYear previous) {
    var form = state.form.copyWith(previousYear: previous);
    form = _withProposal(form);
    _edit(form);
  }

  void updateTarget(AssistantTarget target) =>
      _edit(state.form.copyWith(target: target));

  /// I6 : rétablit la classe proposée.
  void restoreProposal() {
    final form = _withProposal(
      state.form.copyWith(
        target: AssistantTarget(
          academicYearId: state.form.target.academicYearId,
        ),
      ),
    );
    _edit(form);
  }

  /// R9 : la proposition remplit la classe tant qu'elle n'a pas été choisie
  /// à la main.
  AssistantForm _withProposal(AssistantForm form) {
    if (form.target.manual) return form;
    final proposal = state.copyWith(form: form).proposal;
    if (proposal == null) return form;
    return form.copyWith(
      target: AssistantTarget(
        academicYearId: form.target.academicYearId,
        levelGroupId: proposal.group.id,
        levelId: proposal.level.id,
      ),
    );
  }

  void _edit(AssistantForm form) {
    if (form == state.form) return;
    final stillBlocked = state.issues.isEmpty
        ? const <AssistantIssue>[]
        : AssistantValidation.issuesOfScreen(
            state.current,
            form,
            guardiansValid: state.guardiansValid,
          );
    emit(state.copyWith(form: form, issues: stillBlocked));
    _schedule();
  }

  /// L'étape Tuteurs (v1) dit sa validité et si elle a une saisie en cours.
  void guardiansReported({required bool valid, required bool dirty}) {
    if (valid == state.guardiansValid && dirty == state.guardiansDirty) return;
    emit(state.copyWith(guardiansValid: valid, guardiansDirty: dirty));
  }

  /// Une écriture de l'étape Tuteurs a abouti : on relit les fiches.
  @override
  Future<void> guardiansSaved() async {
    final result = await _repository.getDraftDetail(state.enrollmentId);
    if (isClosed) return;
    result.fold(
      (_) {},
      (detail) => emit(
        state.copyWith(
          guardians: detail.parents,
          draftExists: true,
          saveState: SaveState.saved,
          savedAt: _now(),
        ),
      ),
    );
  }

  void attachmentsCounted(int count, {AssistantDocsTally? tally}) {
    if (count != state.attachmentCount || tally != state.docsTally) {
      emit(state.copyWith(attachmentCount: count, docsTally: tally));
    }
  }

  // ─── Brouillon automatique (R3) ───────────────────────────────────────

  @override
  void _cancelSave() {
    _saveTimer?.cancel();
    _saveTimer = null;
  }

  /// R18 : la saisie est supprimée ; plus aucune écriture ne repart.
  bool _discarded = false;

  /// R18 « Supprimer définitivement » : les écritures s'arrêtent, celle qui
  /// tourne finit, puis [discard] efface ce qui existe du brouillon. Rend
  /// `true` quand il n'en reste rien.
  Future<bool> discardWith(
    Future<bool> Function(String enrollmentId) discard,
  ) async {
    _cancelSave();
    _probeTimer?.cancel();
    _discarded = true;
    while (_inFlight != null) {
      await _inFlight;
    }
    // Même sans écriture réussie, une écriture échouée a pu laisser l'élève
    // ou ses pièces sur l'appareil : on demande toujours l'effacement, qui ne
    // fait rien quand il n'y a rien (et rend alors « effacé »).
    if (state.enrollmentId.isEmpty) return true;
    final ok = await discard(state.enrollmentId);
    if (!ok) _discarded = false;
    return ok;
  }

  void _schedule() {
    if (_discarded || state.phase != AssistantPhase.editing) return;
    if (!state.form.identity.hasNames) return;
    _saveTimer?.cancel();
    emit(state.copyWith(saveState: SaveState.saving));
    _saveTimer = Timer(_debounce, () => unawaited(flush()));
  }

  /// Écrit tout de suite ce qui attend (avant une sortie, une confirmation).
  @override
  Future<void> flush() async {
    _saveTimer?.cancel();
    _saveTimer = null;
    // Une seule écriture à la fois : on attend aussi celle qu'une écriture
    // finissante relance aussitôt, puis on réécrit l'état du moment — sinon
    // une confirmation partirait pendant qu'une écriture tourne encore.
    if (_inFlight != null) {
      _pending = true;
      while (_inFlight != null) {
        await _inFlight;
      }
      if (isClosed) return;
    }
    _pending = false;
    if (_discarded || !state.form.identity.hasNames || isClosed) return;
    final done = Completer<void>();
    _inFlight = done.future;
    try {
      final result = await _writer.write(
        target: _draftTarget(),
        form: state.form,
        passedStage: _lastPassedStage(),
      );
      if (isClosed) return;
      result.fold(
        (_) =>
            emit(state.copyWith(saveState: SaveState.idle, saveFailed: true)),
        (_) => emit(
          state.copyWith(
            saveState: _saveTimer == null ? SaveState.saved : SaveState.saving,
            savedAt: _now(),
            draftExists: true,
            saveFailed: false,
            resumed: false,
          ),
        ),
      );
    } finally {
      _inFlight = null;
      done.complete();
    }
    if (_pending) await flush();
  }

  DraftStage _lastPassedStage() {
    final passed = state.passed;
    if (passed.isEmpty) return DraftStage.identity;
    final last = passed.reduce((a, b) => a > b ? a : b);
    return AssistantScreen.values[last].stage;
  }

  // ─── Navigation (R1, R4, I1-I3) ───────────────────────────────────────

  bool get isSkippable =>
      !(state.current == AssistantScreen.guardians && state.guardiansDirty) &&
      AssistantValidation.isSkippable(
        state.current,
        guardianCount: state.guardians.length,
        attachmentCount: state.attachmentCount,
      );

  /// « Continuer » / « Passer cette étape » : l'étape valide passe à la
  /// suivante, sinon elle reste et dit ce qui manque (le bandeau tremble).
  /// Rend `true` quand on a avancé.
  bool next() {
    final issues = AssistantValidation.issuesOfScreen(
      state.current,
      state.form,
      guardiansValid: state.guardiansValid,
    );
    if (issues.isNotEmpty) {
      emit(state.copyWith(issues: issues, attempt: state.attempt + 1));
      return false;
    }
    if (state.current == AssistantScreen.review) return false;
    final next = AssistantScreen.values[state.current.index + 1];
    emit(
      state.copyWith(
        current: next,
        maxReached: next.index > state.maxReached
            ? next.index
            : state.maxReached,
        passed: {...state.passed, state.current.index},
        issues: const [],
        blockedByConfirm: false,
      ),
    );
    _schedule();
    return true;
  }

  void previous() {
    if (state.current.index == 0) return;
    goTo(AssistantScreen.values[state.current.index - 1]);
  }

  /// Frise (I3) : seulement vers un écran déjà atteint.
  void goTo(AssistantScreen screen) {
    if (state.phase != AssistantPhase.editing) return;
    if (screen.index > state.maxReached || screen == state.current) return;
    emit(
      state.copyWith(
        current: screen,
        issues: const [],
        blockedByConfirm: false,
      ),
    );
  }

  /// « Modifier » / « Compléter », ligne de l'aperçu (I3) : l'écran qui
  /// porte la section.
  void goToSection(AssistantStep section) => goTo(AssistantScreen.of(section));

  // ─── Confirmation (R14, R15) ──────────────────────────────────────────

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

  @override
  Future<void> close() {
    _saveTimer?.cancel();
    _probeTimer?.cancel();
    return super.close();
  }
}
