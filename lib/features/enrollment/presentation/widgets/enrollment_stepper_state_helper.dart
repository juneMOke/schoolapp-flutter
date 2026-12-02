import 'package:school_app_flutter/features/enrollment/presentation/context/enrollment_detail_policy.dart';
import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_school_detail.dart';
import 'package:school_app_flutter/features/student/domain/entities/parent_summary.dart';
import 'package:school_app_flutter/features/student/domain/entities/student_detail.dart';

class StepFormState extends Equatable {
  final bool dirty;
  final bool valid;
  final bool saving;

  const StepFormState({
    this.dirty = false,
    this.valid = false,
    this.saving = false,
  });

  bool get canSave => dirty && valid && !saving;

  bool get canContinue => !dirty && valid && !saving;

  StepFormState copyWith({bool? dirty, bool? valid, bool? saving}) {
    return StepFormState(
      dirty: dirty ?? this.dirty,
      valid: valid ?? this.valid,
      saving: saving ?? this.saving,
    );
  }

  @override
  List<Object?> get props => <Object?>[dirty, valid, saving];
}

class EnrollmentStepperStateHelper {
  const EnrollmentStepperStateHelper._();

  /// Le prénom de l'élève est **facultatif** (R2, spec Inscriptions v1) : son
  /// absence rend le dossier « Inscrit — à compléter » (R3), sans le bloquer.
  static bool isPersonalInfoValid(StudentDetail student) {
    return student.lastName.trim().isNotEmpty &&
        student.surname.trim().isNotEmpty &&
        student.birthPlace.trim().isNotEmpty &&
        student.nationality.trim().isNotEmpty &&
        student.dateOfBirth.trim().isNotEmpty;
  }

  /// Toute l'étape Adresse est **facultative** (R2, spec Inscriptions v1) :
  /// une adresse absente ou partielle rend le dossier « Inscrit — à
  /// compléter » (manque ADDRESS = commune ou quartier, R3), sans bloquer
  /// l'inscription. Gardée pour nommer l'étape dans le registre des handlers.
  static bool isAddressValid(StudentDetail student) => true;

  static bool isAcademicInfoValid(EnrollmentSchoolDetail enrollment) {
    return isAcademicPreviousInfoValid(enrollment) &&
        isAcademicTargetInfoValid(enrollment);
  }

  /// Le bloc « école précédente » est **entièrement facultatif** : un enfant
  /// qui entre en première année de maternelle n'a ni école, ni cycle, ni
  /// moyenne, ni rang à déclarer, et devait jusqu'ici en inventer pour
  /// franchir l'étape.
  ///
  /// Il ne reste donc **rien à exiger** ici. Ce qui subsiste — la cohérence de
  /// format d'une valeur effectivement saisie — est vérifié dans le formulaire,
  /// au contact du texte brut : une fois la valeur parsée en `double?`, une
  /// saisie illisible et une case vide sont devenues indiscernables.
  ///
  /// Conservée plutôt que supprimée : elle nomme une étape du parcours, et le
  /// registre des handlers l'appelle. La rendre `true` en bloc est le fait
  /// métier, pas un raccourci.
  static bool isAcademicPreviousInfoValid(EnrollmentSchoolDetail enrollment) =>
      true;

  static bool isAcademicTargetInfoValid(EnrollmentSchoolDetail enrollment) {
    return enrollment.academicYearId.trim().isNotEmpty &&
        enrollment.schoolLevelGroupId.trim().isNotEmpty &&
        enrollment.schoolLevelId.trim().isNotEmpty;
  }

  /// Aucun tuteur n'est exigé (R2) : sans tuteur joignable, le dossier est
  /// « à compléter » (R3). Un tuteur SAISI doit en revanche porter un nom.
  static bool isGuardianInfoValid(List<ParentSummary> parents) {
    return parents.every(
      (parent) =>
          // Prénom facultatif : seul le nom nomme le tuteur.
          parent.lastName.trim().isNotEmpty &&
          // Le téléphone ne conditionne PLUS l'étape (V117) : un tuteur sans
          // numéro existe, et la seule issue que la contrainte laissait à
          // l'opérateur était d'en inventer un.
          (parent.email.trim().isEmpty ||
              RegExp(
                r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
              ).hasMatch(parent.email.trim())),
    );
  }

  static bool isSaveEnabledStep(int step) =>
      step >= 0 && step <= EnrollmentWizardStep.summary.index;

  // Le récapitulatif (dernier pas) n'a pas d'état de formulaire local —
  // il est toujours "prêt à valider".
  static bool _isSummaryStep(int step) =>
      step == EnrollmentWizardStep.summary.index;

  static StepFormState stateForStep(
    Map<int, StepFormState> stepStates,
    int step,
  ) {
    return stepStates[step] ?? const StepFormState();
  }

  static bool canContinueForStep({
    required int currentStep,
    required Map<int, StepFormState> stepStates,
  }) {
    final current = stateForStep(stepStates, currentStep);
    if (isSaveEnabledStep(currentStep)) {
      return current.canContinue;
    }
    if (stepStates.containsKey(currentStep)) {
      return current.valid && !current.saving;
    }
    return true;
  }

  static bool canSaveForStep({
    required int currentStep,
    required Map<int, StepFormState> stepStates,
  }) {
    if (!isSaveEnabledStep(currentStep)) {
      return false;
    }
    // Le step récapitulatif (5) est toujours actionnable.
    if (_isSummaryStep(currentStep)) {
      return true;
    }
    return stateForStep(stepStates, currentStep).canSave;
  }
}
