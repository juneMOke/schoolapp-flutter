import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/components/status/save_state_indicator.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_parent.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_screen.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/assistant_validation.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/level_proposal.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_returning_state.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/local_finance_entities.dart';

enum AssistantPhase {
  /// Le contexte de l'année ou le brouillon se lit.
  loading,

  /// La saisie.
  editing,

  /// « Confirmation… » : bouton inactif (R15).
  confirming,

  /// L'écran de fin.
  confirmed,

  /// Le brouillon à reprendre n'a pas pu se lire.
  loadFailed,
}

/// Les pièces d'un coup d'œil, pour la carte de Vérifier.
class AssistantDocsTally extends Equatable {
  final bool birthCertificate;
  final int reportsFilled;
  final int reportsTotal;

  const AssistantDocsTally({
    required this.birthCertificate,
    required this.reportsFilled,
    required this.reportsTotal,
  });

  @override
  List<Object?> get props => [birthCertificate, reportsFilled, reportsTotal];
}

/// Où en est le matricule sur l'écran de fin (R15, contrat §2.1).
enum MatriculeStatus {
  /// En ligne : on attend l'accusé quelques secondes.
  waiting,

  /// L'accusé est arrivé avec le matricule.
  assigned,

  /// Hors ligne, ou l'accusé tarde : « attribué à la synchronisation ».
  atSync,
}

class AssistantState extends Equatable {
  final AssistantPhase phase;
  final AssistantForm form;
  final AssistantScreen current;

  /// Rang le plus avancé jamais atteint (R4 : retour libre jusque-là).
  final int maxReached;

  /// Écrans quittés par « Continuer » ou « Passer » : ils se cochent.
  final Set<int> passed;

  final String enrollmentId;
  final String studentId;
  final String? academicYearId;
  final String? academicYearName;
  final List<LevelGroupOption> structure;

  /// Le brouillon existe en base (nom + post-nom déjà écrits).
  final bool draftExists;
  final SaveState saveState;
  final DateTime? savedAt;
  final bool saveFailed;

  /// Reprise d'un brouillon : « Brouillon enregistré à l'ouverture ».
  final bool resumed;

  /// Les manques de l'étape après un « Continuer » refusé (D5), et le
  /// compteur qui fait trembler le bandeau à chaque essai.
  final List<AssistantIssue> issues;
  final int attempt;

  /// « Complétez cette étape avant de confirmer. » (R14).
  final bool blockedByConfirm;

  /// L'étape Tuteurs (v1) : sa validité et ses fiches enregistrées.
  final bool guardiansValid;
  final bool guardiansDirty;
  final List<LocalParent> guardians;
  final int attachmentCount;

  /// Le détail des pièces, connu dès que l'étape Pièces s'est ouverte.
  final AssistantDocsTally? docsTally;

  /// Le barème de l'année, toutes classes ; `null` tant qu'il se lit.
  final List<LocalFeeTariff>? tariffs;
  final bool tariffsFailed;

  final bool confirmFailed;
  final MatriculeStatus matriculeStatus;
  final String? matricule;

  /// R5 : l'élève désactivé qui revient.
  final AssistantReturning returning;

  const AssistantState({
    this.phase = AssistantPhase.loading,
    this.form = const AssistantForm(),
    this.current = AssistantScreen.identity,
    this.maxReached = 0,
    this.passed = const {},
    this.enrollmentId = '',
    this.studentId = '',
    this.academicYearId,
    this.academicYearName,
    this.structure = const [],
    this.draftExists = false,
    this.saveState = SaveState.idle,
    this.savedAt,
    this.saveFailed = false,
    this.resumed = false,
    this.issues = const [],
    this.attempt = 0,
    this.blockedByConfirm = false,
    this.guardiansValid = true,
    this.guardiansDirty = false,
    this.guardians = const [],
    this.attachmentCount = 0,
    this.docsTally,
    this.tariffs,
    this.tariffsFailed = false,
    this.confirmFailed = false,
    this.matriculeStatus = MatriculeStatus.waiting,
    this.matricule,
    this.returning = const AssistantReturning(),
  });

  /// La classe proposée d'après l'an dernier (R9).
  LevelProposal? get proposal => LevelProposalResolver.propose(
    structure: structure,
    previousLevelId: form.previousYear.schooling == PreviousSchooling.elsewhere
        ? form.previousYear.levelId
        : null,
    validatedPreviousYear: form.previousYear.validated,
  );

  AssistantState copyWith({
    AssistantPhase? phase,
    AssistantForm? form,
    AssistantScreen? current,
    int? maxReached,
    Set<int>? passed,
    String? enrollmentId,
    String? studentId,
    String? academicYearId,
    String? academicYearName,
    List<LevelGroupOption>? structure,
    bool? draftExists,
    SaveState? saveState,
    DateTime? savedAt,
    bool? saveFailed,
    bool? resumed,
    List<AssistantIssue>? issues,
    int? attempt,
    bool? blockedByConfirm,
    bool? guardiansValid,
    bool? guardiansDirty,
    List<LocalParent>? guardians,
    int? attachmentCount,
    AssistantDocsTally? docsTally,
    List<LocalFeeTariff>? tariffs,
    bool? tariffsFailed,
    bool? confirmFailed,
    MatriculeStatus? matriculeStatus,
    String? matricule,
    AssistantReturning? returning,
  }) => AssistantState(
    phase: phase ?? this.phase,
    form: form ?? this.form,
    current: current ?? this.current,
    maxReached: maxReached ?? this.maxReached,
    passed: passed ?? this.passed,
    enrollmentId: enrollmentId ?? this.enrollmentId,
    studentId: studentId ?? this.studentId,
    academicYearId: academicYearId ?? this.academicYearId,
    academicYearName: academicYearName ?? this.academicYearName,
    structure: structure ?? this.structure,
    draftExists: draftExists ?? this.draftExists,
    saveState: saveState ?? this.saveState,
    savedAt: savedAt ?? this.savedAt,
    saveFailed: saveFailed ?? this.saveFailed,
    resumed: resumed ?? this.resumed,
    issues: issues ?? this.issues,
    attempt: attempt ?? this.attempt,
    blockedByConfirm: blockedByConfirm ?? this.blockedByConfirm,
    guardiansValid: guardiansValid ?? this.guardiansValid,
    guardiansDirty: guardiansDirty ?? this.guardiansDirty,
    guardians: guardians ?? this.guardians,
    attachmentCount: attachmentCount ?? this.attachmentCount,
    docsTally: docsTally ?? this.docsTally,
    tariffs: tariffs ?? this.tariffs,
    tariffsFailed: tariffsFailed ?? this.tariffsFailed,
    confirmFailed: confirmFailed ?? this.confirmFailed,
    matriculeStatus: matriculeStatus ?? this.matriculeStatus,
    matricule: matricule ?? this.matricule,
    returning: returning ?? this.returning,
  );

  @override
  List<Object?> get props => [
    phase,
    form,
    current,
    maxReached,
    passed,
    enrollmentId,
    studentId,
    academicYearId,
    academicYearName,
    structure,
    draftExists,
    saveState,
    savedAt,
    saveFailed,
    resumed,
    issues,
    attempt,
    blockedByConfirm,
    guardiansValid,
    guardiansDirty,
    guardians,
    attachmentCount,
    docsTally,
    tariffs,
    tariffsFailed,
    confirmFailed,
    matriculeStatus,
    matricule,
    returning,
  ];
}
