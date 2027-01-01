import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/draft_stage.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/enrollment_offline_repository.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';

/// Les identifiants d'un brouillon et ce qu'on en sait pour l'écrire.
class AssistantDraftTarget {
  final String enrollmentId;
  final String studentId;
  final String academicYearId;

  /// `NEW_ENROLLMENT`, ou `RE_ENROLLMENT` pour un élève d'une année passée
  /// qui revient (R5, voie REENROLL).
  final String enrollmentType;

  /// R5, voie REACTIVATE : le dossier rattaché est rouvert (correction) dans
  /// la transaction de la première écriture, jamais avant (contrat du dépôt).
  final String? reopenEnrollmentId;

  /// Le matricule d'un élève rattaché (conservé, jamais réattribué).
  final String? matriculationNumber;

  /// La date d'un dossier rattaché, gardée ; `null` = aujourd'hui.
  final String? enrollmentDate;

  const AssistantDraftTarget({
    required this.enrollmentId,
    required this.studentId,
    required this.academicYearId,
    this.enrollmentType = 'NEW_ENROLLMENT',
    this.reopenEnrollmentId,
    this.matriculationNumber,
    this.enrollmentDate,
  });
}

/// Écrit la saisie de l'assistant dans le brouillon local (R3).
///
/// **L'identité d'abord, toujours** : elle crée les deux lignes DRAFT ; toute
/// autre écriture est un `UPDATE … WHERE DRAFT`, qui ne toucherait rien sans
/// elle — et sans erreur. Une écriture = la saisie entière : chaque section
/// est idempotente, et réécrire tout ce qui est connu évite de suivre ce qui
/// a changé.
///
/// D1 (16/12) : un brouillon naît dès nom + post-nom ; les colonnes NOT NULL
/// encore vides (`gender`, `date_of_birth`, `first_name`) reçoivent `''`, que
/// la relecture rend à « absent ». Un brouillon n'est jamais poussé : la
/// confirmation exige l'identité complète.
class AssistantDraftWriter {
  final EnrollmentOfflineRepository _repository;
  final DateTime Function() _now;

  AssistantDraftWriter(this._repository, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  Future<Either<Failure, Unit>> write({
    required AssistantDraftTarget target,
    required AssistantForm form,
    DraftStage? passedStage,
  }) async {
    final id = form.identity;
    if (!id.hasNames) {
      return const Left(ValidationFailure('Nom et post-nom requis'));
    }
    final steps = <Future<Either<Failure, Unit>> Function()>[
      () => _repository.saveDraftIdentity(
        enrollmentId: target.enrollmentId,
        studentId: target.studentId,
        firstName: id.firstName.trim(),
        lastName: id.lastName.trim(),
        surname: id.surname.trim(),
        gender: id.gender ?? '',
        dateOfBirth: id.dateOfBirth ?? '',
        birthPlace: _blankToNull(id.birthPlace),
        nationality: _blankToNull(id.nationality),
        matriculationNumber: target.matriculationNumber,
        enrollmentType: target.enrollmentType,
        status: 'IN_PROGRESS',
        academicYearId: target.academicYearId,
        enrollmentDate: target.enrollmentDate ?? _today(),
        reopenEnrollmentId: target.reopenEnrollmentId,
      ),
      () => _repository.saveDraftAddress(
        studentId: target.studentId,
        city: _blankToNull(form.address.city),
        district: _blankToNull(form.address.district),
        municipality: _blankToNull(form.address.municipality),
        neighborhood: _blankToNull(form.address.neighborhood),
        address: _blankToNull(form.address.address),
        reopenEnrollmentId: target.reopenEnrollmentId,
      ),
      () => _writePrevious(target.enrollmentId, form),
      if (form.target.isComplete)
        () => _repository.saveDraftTargetAcademic(
          enrollmentId: target.enrollmentId,
          schoolLevelId: form.target.levelId,
          schoolLevelGroupId: form.target.levelGroupId,
          reopenEnrollmentId: target.reopenEnrollmentId,
        ),
    ];
    for (final step in steps) {
      final result = await step();
      if (result.isLeft()) return result;
    }
    // Chaque section a posé sa propre étape : on remet la dernière franchie.
    return _repository.markDraftStage(
      enrollmentId: target.enrollmentId,
      stage: passedStage ?? DraftStage.identity,
    );
  }

  Future<Either<Failure, Unit>> _writePrevious(
    String enrollmentId,
    AssistantForm form,
  ) {
    final p = form.previousYear;
    final elsewhere = p.schooling.carriesDetails;
    return _repository.saveDraftPreviousAcademic(
      enrollmentId: enrollmentId,
      previousSchoolName: elsewhere ? _blankToNull(p.schoolName) : null,
      previousAcademicYear: elsewhere ? _blankToNull(p.academicYear) : null,
      previousSchoolLevelGroup: elsewhere
          ? _blankToNull(p.levelGroupName)
          : null,
      previousSchoolLevel: elsewhere ? _blankToNull(p.levelName) : null,
      previousRate: elsewhere ? p.rate : null,
      previousRank: elsewhere ? p.rank : null,
      validatedPreviousYear: elsewhere ? p.validated : null,
      formerStudent:
          form.identity.formerStudent ||
          p.schooling == PreviousSchooling.ourSchool,
      previousSchoolLevelId: elsewhere ? p.levelId : null,
      writePreviousSchoolLevelId: true,
      // Q9 : « Première école » est rangée, les sept champs restent vides.
      firstSchooling: p.schooling == PreviousSchooling.firstSchool,
    );
  }

  String _today() {
    final d = _now();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)}';
  }

  static String? _blankToNull(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
