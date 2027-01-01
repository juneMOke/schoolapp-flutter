import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/enrollment_offline_repository.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/assistant_validation.dart';

/// Où en est l'enregistrement (M3, M4).
enum DossierSaveStatus { idle, saving, error, saved }

/// Ce que dit le message rouge d'une section (R5, Q6).
enum DossierEditErrorKind {
  /// « Il manque : nom. » — l'identité, dans l'ordre de l'assistant.
  missing,

  /// « La moyenne va de 0 à 100. »
  rate,

  /// « Un numéro est incomplet ou déjà utilisé par un autre parent. »
  guardians,

  /// L'enregistrement local a échoué : saisie gardée, « Réessayer » (Q6).
  failed,
}

/// Le refus d'un enregistrement : la PREMIÈRE section fautive (R6).
class DossierEditError extends Equatable {
  final DossierSection section;
  final DossierEditErrorKind kind;
  final List<AssistantIssue> issues;
  final Failure? failure;

  const DossierEditError({
    required this.section,
    required this.kind,
    this.issues = const [],
    this.failure,
  });

  @override
  List<Object?> get props => [section, kind, issues, failure];
}

/// Ce que l'étape Tuteurs (v1) rapporte d'elle-même.
class DossierGuardiansReport extends Equatable {
  final bool valid;
  final bool dirty;

  /// Les tuteurs remis par l'étape (« Enregistrer », rattachement) ; `null`
  /// tant qu'elle n'a rien remis.
  final List<ConfirmParentDraft>? drafts;

  const DossierGuardiansReport({
    this.valid = true,
    this.dirty = false,
    this.drafts,
  });

  DossierGuardiansReport copyWith({
    bool? valid,
    bool? dirty,
    List<ConfirmParentDraft>? drafts,
  }) => DossierGuardiansReport(
    valid: valid ?? this.valid,
    dirty: dirty ?? this.dirty,
    drafts: drafts ?? this.drafts,
  );

  @override
  List<Object?> get props => [valid, dirty, drafts];
}

/// L'étape Tuteurs, lue à l'instant de l'enregistrement : `drafts` à
/// `null` tant qu'elle n'a pas été touchée.
typedef DossierGuardiansPull = DossierGuardiansReport Function();

/// La modification du dossier : sections ouvertes, saisie gardée par
/// section, sections touchées, enregistrement.
class DossierEditState extends Equatable {
  /// Les sections en formulaire, dans l'ordre de l'écran.
  final List<DossierSection> open;

  /// « Modifier le dossier » (R6) : toutes s'enregistrent ensemble.
  final bool all;

  final AssistantIdentity identity;
  final AssistantAddress address;
  final AssistantPreviousYear previousYear;
  final DossierGuardiansReport guardians;

  /// Les sections ouvertes dont la saisie diffère du dossier (R8).
  final List<DossierSection> dirty;

  final DossierSaveStatus status;
  final DossierEditError? error;

  /// Chaque refus rejoue le tremblement (M3).
  final int attempt;

  /// Les sections du dernier enregistrement réussi, et son numéro (M4 :
  /// halo, message, défilement).
  final List<DossierSection> saved;
  final int savedTick;

  const DossierEditState({
    this.open = const [],
    this.all = false,
    this.identity = const AssistantIdentity(),
    this.address = const AssistantAddress(),
    this.previousYear = const AssistantPreviousYear(),
    this.guardians = const DossierGuardiansReport(),
    this.dirty = const [],
    this.status = DossierSaveStatus.idle,
    this.error,
    this.attempt = 0,
    this.saved = const [],
    this.savedTick = 0,
  });

  bool get editing => open.isNotEmpty;
  bool get saving => status == DossierSaveStatus.saving;
  bool get hasChanges => dirty.isNotEmpty;
  bool isOpen(DossierSection s) => open.contains(s);

  /// La section ouverte seule (mode « une section »), sinon `null`.
  DossierSection? get single => !all && open.length == 1 ? open.single : null;

  /// La saisie des trois sections de l'assistant.
  AssistantForm get form => AssistantForm(
    identity: identity,
    address: address,
    previousYear: previousYear,
  );

  /// Montre la saisie [f] (les trois sections de l'assistant).
  DossierEditState showing(AssistantForm f) => copyWith(
    identity: f.identity,
    address: f.address,
    previousYear: f.previousYear,
  );

  DossierEditState copyWith({
    List<DossierSection>? open,
    bool? all,
    AssistantIdentity? identity,
    AssistantAddress? address,
    AssistantPreviousYear? previousYear,
    DossierGuardiansReport? guardians,
    List<DossierSection>? dirty,
    DossierSaveStatus? status,
    DossierEditError? Function()? error,
    int? attempt,
    List<DossierSection>? saved,
    int? savedTick,
  }) => DossierEditState(
    open: open ?? this.open,
    all: all ?? this.all,
    identity: identity ?? this.identity,
    address: address ?? this.address,
    previousYear: previousYear ?? this.previousYear,
    guardians: guardians ?? this.guardians,
    dirty: dirty ?? this.dirty,
    status: status ?? this.status,
    error: error == null ? this.error : error(),
    attempt: attempt ?? this.attempt,
    saved: saved ?? this.saved,
    savedTick: savedTick ?? this.savedTick,
  );

  @override
  List<Object?> get props => [
    open,
    all,
    identity,
    address,
    previousYear,
    guardians,
    dirty,
    status,
    error,
    attempt,
    saved,
    savedTick,
  ];
}
