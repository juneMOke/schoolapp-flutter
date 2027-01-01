part of 'assistant_cubit.dart';

/// v2.2 (R8, contrat §4b) : « Déjà chez nous ». L'élève de l'an dernier se
/// retrouve dans la cohorte N-1 de la tablette ; « Rattacher » suit la voie
/// REENROLL (même élève, inscription neuve `RE_ENROLLMENT`) et remplit
/// l'année précédente comme le lot de réinscription.
mixin _AssistantCohortFlow on Cubit<AssistantState>, _AssistantReturningFlow {
  void updatePreviousYear(AssistantPreviousYear previous);

  /// Les élèves de l'an dernier encore sans dossier cette année. Un échec
  /// de lecture rend une liste vide.
  Future<List<ReenrollmentCandidate>> cohort() async {
    final result = await _repository.searchReenrollmentCohort();
    return result.fold(
      (_) => const [],
      (r) => CohortSearch.open(r, draftStudentId: state.studentId),
    );
  }

  /// I6 : « Rattacher ».
  Future<void> attachFromCohort(ReenrollmentCandidate c) async {
    final port = _returningPort;
    if (port == null ||
        state.returning.busy ||
        state.returning.attached != null) {
      return;
    }
    _cancelSave();
    _probeTimer?.cancel();
    final draftStudent = state.studentId;
    final typed = state.form.identity;
    final first = c.firstName.trim();
    final place = c.birthPlace?.trim() ?? '';
    emit(
      state.copyWith(
        studentId: c.studentId,
        form: state.form.copyWith(
          identity: typed.copyWith(
            lastName: c.lastName,
            surname: c.surname ?? typed.surname,
            firstName: first.isEmpty ? typed.firstName : first,
            // Une date ou un sexe absents du dossier N-1 ne vident pas ceux
            // que la secrétaire a déjà saisis.
            dateOfBirth: () => c.dateOfBirth.trim().isEmpty
                ? typed.dateOfBirth
                : c.dateOfBirth,
            gender: () => c.gender.trim().isEmpty ? typed.gender : c.gender,
            birthPlace: place.isEmpty ? typed.birthPlace : place,
            formerStudent: true,
          ),
        ),
        returning: state.returning.copyWith(
          candidate: () => null,
          failure: () => null,
          attached: () => AssistantAttachment(
            path: ReturnPath.reenroll,
            studentId: c.studentId,
            displayName: CohortSearch.nameOf(c),
            matricule: c.matriculationNumber,
            shownMatricule: c.displayMatricule,
            enrollmentType: EnrollmentType.reEnrollment.apiValue,
          ),
        ),
      ),
    );
    final levelId = c.previousSchoolLevelId;
    final group = state.structure
        .where((g) => g.levels.any((l) => l.id == levelId))
        .firstOrNull;
    updatePreviousYear(
      AssistantPreviousYear(
        schooling: PreviousSchooling.ourSchool,
        schoolName: c.previousSchoolName ?? '',
        academicYear: CohortSearch.previousYearName(state.academicYearName),
        levelGroupId: group?.group.id,
        levelGroupName: c.previousSchoolLevelGroupName ?? group?.group.name,
        levelId: levelId,
        levelName: c.previousSchoolLevelName,
        validated: CohortSearch.validatedOf(c.outcome),
      ),
    );
    // Le brouillon passe d'abord à l'élève existant, puis l'élève provisoire
    // part : l'inverse laisserait une inscription sans élève.
    await flush();
    if (isClosed || state.saveFailed) return;
    await _discardProvisional(port, draftStudent, c.studentId);
  }

  /// R6 « Ce n'est pas le même élève : continuer » (contrat §4c) : retenu
  /// sur le brouillon, poussé en `student.confirmedNotDuplicate`.
  @override
  Future<void> confirmNotDuplicate() async {
    await flush();
    if (isClosed || !state.draftExists) return;
    await _repository.markNotDuplicate(state.enrollmentId);
  }

  /// R6 · élève de l'an dernier retrouvé par la fenêtre des doublons : la
  /// voie de « Déjà chez nous ».
  ///
  /// Même filtre que la recherche (`CohortSearch.open`) : un élève déjà
  /// réinscrit, déjà dans un lot ou dans un dossier de l'année n'est pas
  /// rattaché une seconde fois.
  Future<bool> attachCohortStudent(String studentId) async {
    final open = await cohort();
    final c = open.where((c) => c.studentId == studentId).firstOrNull;
    if (c == null || isClosed) return false;
    await attachFromCohort(c);
    return state.returning.attached != null;
  }

  /// R6 / R7 · élève désactivé retrouvé par la fenêtre des doublons :
  /// « Rattacher à son dossier » (REACTIVATE), comme l'encadré en ligne.
  Future<bool> attachSuspendedStudent({
    required String studentId,
    required String enrollmentId,
    required String lastName,
    required String surname,
    String? firstName,
  }) async {
    final yearId = state.academicYearId;
    if (yearId == null || state.returning.attached != null) return false;
    emit(
      state.copyWith(
        returning: state.returning.copyWith(
          candidate: () => ReturningCandidate(
            studentId: studentId,
            lastName: lastName,
            surname: surname,
            firstName: firstName,
            path: ReturnPath.reactivate,
            deactivation: ReturningDeactivation(
              enrollmentId: enrollmentId,
              academicYearId: yearId,
              suspendedAt: '',
            ),
          ),
        ),
      ),
    );
    await attachReturning();
    return state.returning.attached != null;
  }

  /// I13 « Voir sa classe » : les inscrits de l'année au niveau confirmé.
  Future<List<LocalEnrollmentListItem>> classmates() async {
    final levelId = state.form.target.levelId;
    if (levelId == null) return const [];
    final result = await _repository.searchCurrentYearEnrolledByAcademicInfo(
      academicYearId: state.academicYearId,
      schoolLevelId: levelId,
    );
    return result.fold((_) => const [], (list) => list);
  }
}
