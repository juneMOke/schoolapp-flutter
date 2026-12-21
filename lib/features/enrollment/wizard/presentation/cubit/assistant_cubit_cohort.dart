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
            dateOfBirth: () => c.dateOfBirth,
            gender: () => c.gender,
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
    await port.discard(studentId: draftStudent);
  }
}
