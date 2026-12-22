import 'package:school_app_flutter/features/enrollment/offline/domain/entities/enrollment_offline_enums.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_enrollment_detail.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';

/// Le brouillon relu, rendu à la forme de l'assistant.
abstract final class AssistantFormMapper {
  /// « Déjà chez nous » : seul « ancien élève » le dit une fois rangé. Il
  /// vient alors du choix, plus de l'identité — en changer doit l'effacer.
  static AssistantForm asOurs(AssistantForm form) => form.copyWith(
    identity: form.identity.copyWith(formerStudent: false),
    previousYear: form.previousYear.copyWith(
      schooling: PreviousSchooling.ourSchool,
    ),
  );

  /// Le brouillon relu, rendu à la forme de l'assistant (D1 : `''` = absent).
  static AssistantForm formOf(
    LocalEnrollmentDetail detail, {
    required String fallbackYearId,
  }) {
    final s = detail.student;
    final e = detail.enrollment;
    final hasPrevious =
        [
          e.previousSchoolName,
          e.previousAcademicYear,
          e.previousSchoolLevelGroup,
          e.previousSchoolLevel,
        ].any((v) => (v ?? '').trim().isNotEmpty) ||
        e.previousRate != null ||
        e.previousRank != null ||
        e.validatedPreviousYear != null;
    return AssistantForm(
      identity: AssistantIdentity(
        lastName: s.lastName,
        surname: s.surname ?? '',
        firstName: s.firstName,
        dateOfBirth: s.dateOfBirth.trim().isEmpty ? null : s.dateOfBirth,
        // Une date vide sur un brouillon qui a passé l'identité, ou sur un
        // dossier confirmé : l'agent l'avait dite inconnue.
        birthDateUnknown:
            s.dateOfBirth.trim().isEmpty &&
            (e.draftStage != null ||
                e.status != OfflineEnrollmentStatus.inProgress),
        birthPlace: s.birthPlace ?? '',
        birthPlaceUnknown:
            (s.birthPlace ?? '').trim().isEmpty &&
            (e.draftStage != null ||
                e.status != OfflineEnrollmentStatus.inProgress),
        nationality: s.nationality,
        gender: s.genderUnset ? null : s.gender.apiValue,
        formerStudent: e.formerStudent,
      ),
      address: AssistantAddress(
        city: s.city,
        district: s.district,
        municipality: s.municipality,
        neighborhood: s.neighborhood,
        address: s.address ?? '',
      ),
      previousYear: hasPrevious
          ? AssistantPreviousYear(
              schooling: PreviousSchooling.elsewhere,
              schoolName: e.previousSchoolName ?? '',
              academicYear: e.previousAcademicYear,
              levelGroupName: e.previousSchoolLevelGroup,
              levelId: e.previousSchoolLevelId,
              levelName: e.previousSchoolLevel,
              rate: e.previousRate,
              rank: e.previousRank,
              validated: e.validatedPreviousYear,
            )
          // Q9 : « Première école » est rangée (`first_schooling`) ; sans
          // elle, un brouillon relu revenait à « pas encore répondu ».
          : (e.firstSchooling
                ? const AssistantPreviousYear(
                    schooling: PreviousSchooling.firstSchool,
                  )
                : const AssistantPreviousYear()),
      target: AssistantTarget(
        academicYearId: e.academicYearId.isEmpty
            ? fallbackYearId
            : e.academicYearId,
        levelGroupId: e.schoolLevelGroupId,
        levelId: e.schoolLevelId,
        manual: (e.schoolLevelId ?? '').isNotEmpty,
      ),
    );
  }
}

/// Les valeurs par défaut d'une nouvelle saisie, reprises de la v1.
abstract final class AssistantDefaults {
  static const nationality = 'Congolaise (R.D. Congo)';
  static const city = 'Kinshasa';
}
