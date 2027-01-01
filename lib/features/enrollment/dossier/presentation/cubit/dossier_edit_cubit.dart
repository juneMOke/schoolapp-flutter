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

  /// L'étape Tuteurs telle qu'à l'écran, lue à chaque « Enregistrer » :
  /// jamais une copie remise plus tôt (rattachement, puis retouche).
  DossierGuardiansPull? _pullGuardians;

  DossierEditCubit(this._repository) : super(const DossierEditState());

  /// Le dossier relu (ouverture, puis chaque changement) : les sections
  /// fermées reprennent ses valeurs.
  void viewChanged(DossierView view) {
    _view = view;
    final fresh = DossierEditRules.formOf(view);
    bool closed(DossierSection s) => !state.isOpen(s);
    _base = DossierEditRules.merge(_base, fresh, closed);
    _emit(state.showing(DossierEditRules.merge(state.form, fresh, closed)));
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
    if (state.saving) return;
    final open = [...state.open]..remove(s);
    _emit(
      _reset(state, [s]).copyWith(open: open, all: open.isEmpty ? false : null),
    );
  }

  /// « Annuler » de la barre sombre, ou sortie confirmée : tout se referme.
  void cancelAll() {
    if (state.saving) return;
    _emit(_reset(state, state.open).copyWith(open: const [], all: false));
  }

  void updateIdentity(AssistantIdentity v) =>
      _emit(state.copyWith(identity: v));
  void updateAddress(AssistantAddress v) => _emit(state.copyWith(address: v));
  void updatePreviousYear(AssistantPreviousYear v) =>
      _emit(state.copyWith(previousYear: v));

  /// L'étape Tuteurs se branche : [pull] rend sa saisie à l'instant.
  void bindGuardians(DossierGuardiansPull pull) => _pullGuardians = pull;

  /// Débranche [pull] seulement : une étape remontée a pu se brancher avant
  /// que l'ancienne ne parte.
  void unbindGuardians(DossierGuardiansPull pull) {
    if (_pullGuardians == pull) _pullGuardians = null;
  }

  void guardiansReported({required bool valid, required bool dirty}) => _emit(
    state.copyWith(
      guardians: state.guardians.copyWith(valid: valid, dirty: dirty),
    ),
  );

  void guardiansSubmitted(List<ConfirmParentDraft> drafts) => _emit(
    state.copyWith(guardians: state.guardians.copyWith(drafts: drafts)),
  );

  /// « Enregistrer » d'une section (I2).
  Future<void> save(DossierSection s) => _save([s]);

  /// « Enregistrer les modifications » (R6).
  Future<void> saveAll() => _save(state.open);

  Future<void> _save(List<DossierSection> sections) async {
    final view = _view;
    if (view == null || state.saving || sections.isEmpty) return;
    final pull = _pullGuardians;
    if (sections.contains(DossierSection.guardians) && pull != null) {
      // La saisie à l'écran (ou ce qui y manque), pas la dernière remise.
      _emit(state.copyWith(guardians: pull()));
    }
    // Seules les sections touchées se contrôlent et partent : une section
    // ouverte par « Modifier le dossier » sans y toucher ne bloque rien.
    final touched = [
      for (final s in sections)
        if (state.dirty.contains(s)) s,
    ];
    final issue = DossierEditRules.firstIssue(touched, state);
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
    final drafts = state.guardians.drafts;
    final sent = [
      for (final s in touched)
        // Des tuteurs jamais remis ne partent pas : une liste vide
        // détacherait tous ceux du dossier.
        if (DossierEditRules.saved.contains(s) &&
            (s != DossierSection.guardians || drafts != null))
          s,
    ];
    // Rien de changé : la section se referme en silence (ni message, ni
    // halo).
    if (sent.isEmpty) return _closeQuietly(sections);
    final edit = DossierEdit(
      enrollmentId: view.detail.enrollment.id,
      sections: sent.toSet(),
      identity: state.identity,
      address: state.address,
      previousYear: state.previousYear,
      guardians: drafts ?? const [],
    );
    _emit(state.copyWith(status: DossierSaveStatus.saving, error: () => null));
    final result = await _repository.save(edit);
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
        // La saisie ENVOYÉE devient le dossier : la relecture suivra.
        _base = DossierEditRules.merge(
          _base,
          AssistantForm(
            identity: edit.identity,
            address: edit.address,
            previousYear: edit.previousYear,
          ),
          sent.contains,
        );
        _closed(sections, saved: sent);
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

  void _closeQuietly(List<DossierSection> sections) {
    final open = [...state.open]..removeWhere(sections.contains);
    _emit(
      _reset(
        state,
        sections,
      ).copyWith(open: open, all: open.isEmpty ? false : null),
    );
  }

  /// Les sections [sections] reprennent la saisie de départ.
  DossierEditState _reset(DossierEditState s, List<DossierSection> sections) {
    final error = s.error;
    return s
        .showing(DossierEditRules.merge(s.form, _base, sections.contains))
        .copyWith(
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
