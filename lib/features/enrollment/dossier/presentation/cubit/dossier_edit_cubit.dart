import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/repositories/dossier_repository.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_edit_rules.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_edit_state.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/enrollment_offline_repository.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';

/// La modification du dossier (R5 à R8, I1 à I4) : une section seule ou
/// « Modifier le dossier », la saisie gardée par section, les contrôles de
/// l'assistant, puis UN enregistrement local (`DossierRepository.save`).
///
/// Rien n'est écrit tant que « Enregistrer » n'a pas réussi : annuler rend
/// la section telle qu'au dossier.
class DossierEditCubit extends Cubit<DossierEditState> {
  final DossierRepository _repository;

  DossierView? _view;

  /// La saisie de départ de chaque section : le dossier tel qu'il était à
  /// l'ouverture de la section (une relecture ne touche pas une section
  /// ouverte).
  AssistantForm _base = const AssistantForm();

  /// L'étape Tuteurs remet ses tuteurs à la demande (« Enregistrer »).
  VoidCallback? _flushGuardians;

  DossierEditCubit(this._repository) : super(const DossierEditState());

  /// Le dossier relu (ouverture, puis chaque changement) : les sections
  /// fermées reprennent ses valeurs.
  void viewChanged(DossierView view) {
    _view = view;
    final fresh = DossierEditRules.formOf(view);
    bool closed(DossierSection s) => !state.isOpen(s);
    _base = _base.copyWith(
      identity: closed(DossierSection.identity) ? fresh.identity : null,
      address: closed(DossierSection.address) ? fresh.address : null,
      previousYear: closed(DossierSection.schooling)
          ? fresh.previousYear
          : null,
    );
    _emit(
      state.copyWith(
        identity: closed(DossierSection.identity) ? fresh.identity : null,
        address: closed(DossierSection.address) ? fresh.address : null,
        previousYear: closed(DossierSection.schooling)
            ? fresh.previousYear
            : null,
      ),
    );
  }

  /// « Modifier » d'une section (I1, I4). En mode « une section », une autre
  /// section ouverte se referme (l'écran demande d'abord si elle est
  /// modifiée).
  void open(DossierSection s) {
    if (!s.editable || state.saving) return;
    if (state.isOpen(s)) return;
    final others = state.all ? state.open : const <DossierSection>[];
    _emit(_reset(state, [s]).copyWith(open: _ordered([...others, s])));
  }

  /// « Modifier le dossier » (I3, R6) : cinq sections en formulaire.
  void openAll() {
    if (state.saving) return;
    final opening = DossierEditRules.allSections
        .where((s) => !state.isOpen(s))
        .toList();
    _emit(
      _reset(
        state,
        opening,
      ).copyWith(open: DossierEditRules.allSections, all: true),
    );
  }

  /// « Annuler » d'une section : elle revient à la lecture, saisie perdue.
  void cancel(DossierSection s) {
    final open = [...state.open]..remove(s);
    _emit(
      _reset(state, [s]).copyWith(open: open, all: open.isEmpty ? false : null),
    );
  }

  /// « Annuler » de la barre sombre, ou sortie confirmée : tout se referme.
  void cancelAll() =>
      _emit(_reset(state, state.open).copyWith(open: const [], all: false));

  void updateIdentity(AssistantIdentity v) =>
      _emit(state.copyWith(identity: v));
  void updateAddress(AssistantAddress v) => _emit(state.copyWith(address: v));
  void updatePreviousYear(AssistantPreviousYear v) =>
      _emit(state.copyWith(previousYear: v));

  /// L'étape Tuteurs se branche : [flush] lui fait remettre ses tuteurs.
  void bindGuardians(VoidCallback? flush) => _flushGuardians = flush;

  void guardiansReported({required bool valid, required bool dirty}) => _emit(
    state.copyWith(
      guardians: DossierGuardiansReport(
        valid: valid,
        dirty: dirty,
        drafts: state.guardians.drafts,
      ),
    ),
  );

  void guardiansSubmitted(List<ConfirmParentDraft> drafts) => _emit(
    state.copyWith(
      guardians: DossierGuardiansReport(
        valid: state.guardians.valid,
        dirty: state.guardians.dirty,
        drafts: drafts,
      ),
    ),
  );

  /// « Enregistrer » d'une section (I2).
  Future<void> save(DossierSection s) => _save([s]);

  /// « Enregistrer les modifications » (R6).
  Future<void> saveAll() => _save(state.open);

  Future<void> _save(List<DossierSection> sections) async {
    final view = _view;
    if (view == null || state.saving || sections.isEmpty) return;
    if (sections.contains(DossierSection.guardians) && state.guardians.dirty) {
      // L'étape remet ses tuteurs (ou montre ce qui manque) avant le contrôle.
      _flushGuardians?.call();
    }
    final issue = DossierEditRules.firstIssue(sections, state);
    if (issue != null) {
      _emit(
        state.copyWith(
          status: DossierSaveStatus.error,
          error: () => issue,
          attempt: state.attempt + 1,
        ),
      );
      return;
    }
    final sent = [
      for (final s in sections)
        if (DossierEditRules.saved.contains(s) && state.dirty.contains(s)) s,
    ];
    if (sent.isEmpty) return _closed(sections, saved: sections);
    _emit(state.copyWith(status: DossierSaveStatus.saving, error: () => null));
    final result = await _repository.save(
      DossierEdit(
        enrollmentId: view.detail.enrollment.id,
        sections: sent.toSet(),
        identity: state.identity,
        address: state.address,
        previousYear: state.previousYear,
        guardians: state.guardians.drafts ?? const [],
      ),
    );
    if (isClosed) return;
    result.fold(
      (failure) => _emit(
        state.copyWith(
          status: DossierSaveStatus.error,
          error: () => DossierEditRules.errorOf(failure, sent, state),
          attempt: state.attempt + 1,
        ),
      ),
      (_) {
        // La saisie enregistrée devient le dossier : la relecture suivra.
        _base = _base.copyWith(
          identity: sent.contains(DossierSection.identity)
              ? state.identity
              : null,
          address: sent.contains(DossierSection.address) ? state.address : null,
          previousYear: sent.contains(DossierSection.schooling)
              ? state.previousYear
              : null,
        );
        _closed(sections, saved: sections);
      },
    );
  }

  void _closed(
    List<DossierSection> sections, {
    required List<DossierSection> saved,
  }) {
    final open = [...state.open]..removeWhere(sections.contains);
    _emit(
      state.copyWith(
        open: open,
        all: open.isEmpty ? false : null,
        status: DossierSaveStatus.saved,
        error: () => null,
        guardians: sections.contains(DossierSection.guardians)
            ? const DossierGuardiansReport()
            : null,
        saved: _ordered(saved),
        savedTick: state.savedTick + 1,
      ),
    );
  }

  /// Les sections [sections] reprennent la saisie de départ.
  DossierEditState _reset(DossierEditState s, List<DossierSection> sections) {
    final error = s.error;
    return s.copyWith(
      identity: sections.contains(DossierSection.identity)
          ? _base.identity
          : null,
      address: sections.contains(DossierSection.address) ? _base.address : null,
      previousYear: sections.contains(DossierSection.schooling)
          ? _base.previousYear
          : null,
      guardians: sections.contains(DossierSection.guardians)
          ? const DossierGuardiansReport()
          : null,
      status: DossierSaveStatus.idle,
      error: () =>
          error != null && sections.contains(error.section) ? null : error,
    );
  }

  /// Recalcule les sections touchées à chaque émission.
  void _emit(DossierEditState next) {
    if (isClosed) return;
    final dirty = [
      for (final s in next.open)
        if (DossierEditRules.differs(s, next, _base)) s,
    ];
    emit(next.copyWith(dirty: dirty));
  }

  static List<DossierSection> _ordered(Iterable<DossierSection> sections) => [
    for (final s in DossierSection.values)
      if (sections.contains(s)) s,
  ];
}
