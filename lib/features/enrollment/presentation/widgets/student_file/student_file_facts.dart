import 'package:school_app_flutter/core/helpers/initials_helper.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_detail.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/presentation/context/enrollment_detail_policy.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_summary/summary_utils.dart';
import 'package:school_app_flutter/features/student/domain/entities/parent_summary.dart';
import 'package:school_app_flutter/features/student/domain/entities/student_detail.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Statut du dossier dans la bande d'informations (V5).
enum StudentFileStatus { confirmed, toComplete, suspended }

/// Ce que la vue dossier calcule à partir du dossier : règles V4-V9 et
/// V15, sans widget, pour être vérifiées seules.
abstract final class StudentFileFacts {
  /// Nom · Post-nom · Prénom (R33).
  static String fullName(StudentDetail student) => PersonNameFormat.full(
    lastName: student.lastName,
    surname: student.surname,
    firstName: student.firstName,
  );

  /// Nom + Prénom (R34) ; sans prénom, le dernier mot du nom complet — le
  /// post-nom — plutôt que la première lettre doublée (V15).
  static String initials(StudentDetail student) => InitialsHelper.initialsFrom(
    student.firstName.trim().isNotEmpty ? student.firstName : student.surname,
    student.lastName,
  );

  /// Âge révolu à [today] ; `null` sans date de naissance lisible.
  static int? ageOn(String dateOfBirth, DateTime today) {
    final born = DateTime.tryParse(dateOfBirth.trim());
    if (born == null) return null;
    var age = today.year - born.year;
    if (today.month < born.month ||
        (today.month == born.month && today.day < born.day)) {
      age--;
    }
    return age < 0 ? null : age;
  }

  /// « 10 septembre 2013 » ; la chaîne telle quelle si elle ne se lit pas.
  static String? birthDate(String dateOfBirth, AppLocalizations l10n) {
    final raw = dateOfBirth.trim();
    if (raw.isEmpty) return null;
    final born = DateTime.tryParse(raw);
    return born == null ? raw : l10n.studentFileLongDate(born);
  }

  /// Le tuteur principal de la bande (DV3) : le premier marqué principal qui
  /// a un numéro, sinon le premier qui en a un.
  static ParentSummary? primaryGuardian(List<ParentSummary> parents) {
    final reachable = [
      for (final p in parents)
        if (p.allPhones.isNotEmpty) p,
    ];
    if (reachable.isEmpty) return null;
    return reachable.firstWhere(
      (p) => p.primaryGuardian,
      orElse: () => reachable.first,
    );
  }

  static StudentFileStatus status({
    required List<DossierGap> gaps,
    required bool suspended,
  }) {
    if (suspended) return StudentFileStatus.suspended;
    return gaps.isEmpty
        ? StudentFileStatus.confirmed
        : StudentFileStatus.toComplete;
  }

  /// L'étape de l'assistant où se comble un manque (V9).
  static EnrollmentWizardStep stepForGap(DossierGap gap) => switch (gap) {
    DossierGap.firstName => EnrollmentWizardStep.personalInfo,
    DossierGap.birthDate => EnrollmentWizardStep.personalInfo,
    DossierGap.birthPlace => EnrollmentWizardStep.personalInfo,
    DossierGap.nationality => EnrollmentWizardStep.personalInfo,
    DossierGap.address => EnrollmentWizardStep.address,
    DossierGap.previousYear => EnrollmentWizardStep.previousAcademic,
    DossierGap.guardian => EnrollmentWizardStep.guardian,
  };

  /// « Primaire · 2ème primaire », ou `null` sans classe visée.
  static String? targetClass(
    EnrollmentDetail detail,
    AcademicYearContext? context,
  ) {
    final student = detail.studentDetail;
    final school = detail.enrollmentDetail;
    final groupId = school.schoolLevelGroupId.trim().isNotEmpty
        ? school.schoolLevelGroupId
        : student.schoolLevelGroup.id;
    final levelId = school.schoolLevelId.trim().isNotEmpty
        ? school.schoolLevelId
        : student.schoolLevel.id;
    final group = EnrollmentSummaryUtils.resolveTargetGroupName(
      bootstrap: context,
      groupId: groupId,
      fallbackName: student.schoolLevelGroup.name,
    ).trim();
    final level = EnrollmentSummaryUtils.resolveTargetLevelName(
      bootstrap: context,
      groupId: groupId,
      levelId: levelId,
      fallbackName: student.schoolLevel.name,
    ).trim();
    final parts = [group, level].where((p) => p.isNotEmpty).toList();
    return parts.isEmpty ? null : parts.join(' · ');
  }

  /// Nom de l'année du dossier, quand c'est celle du contexte chargé.
  static String? yearName(EnrollmentDetail detail, AcademicYearContext? ctx) {
    final year = ctx?.academicYear;
    if (year == null) return null;
    final id = detail.enrollmentDetail.academicYearId.trim();
    return id.isEmpty || id == year.id ? year.name : null;
  }
}
