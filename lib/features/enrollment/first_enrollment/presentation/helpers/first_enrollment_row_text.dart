import 'package:school_app_flutter/core/formatters/local_date_time_format.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';
import 'package:school_app_flutter/features/enrollment/presentation/context/enrollment_detail_policy.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/enrollment_offline_enums.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_screen.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/shell/assistant_step_meta.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « KABONGO LWANGA Esther » : le nom de l'élève par la règle commune.
String feStudentName(FirstEnrollmentRow row) => PersonNameFormat.full(
  lastName: row.lastName,
  surname: row.surname,
  firstName: row.firstName,
);

/// Les textes d'une ligne (D4, D7) qui se calculent : âge, méta, étape d'un
/// brouillon, ancienneté.
abstract final class FirstEnrollmentRowText {
  /// L'âge en années révolues au jour de l'école.
  static int? ageOn(DateTime? birth, DateTime today) {
    if (birth == null) return null;
    var age = today.year - birth.year;
    if (today.month < birth.month ||
        (today.month == birth.month && today.day < birth.day)) {
      age--;
    }
    return age < 0 ? null : age;
  }

  /// R14 (v2.2) : « Fille · 9 ans · née le 14/06/2017 » — la date de
  /// **naissance** ; sans date, ni âge ni « née le ». La classe se pose
  /// devant, en gras, par [FeIdentity].
  static String meta(
    FirstEnrollmentRow row,
    DateTime today,
    AppLocalizations l10n,
  ) {
    final birth = row.dateOfBirth;
    final age = ageOn(birth, today);
    final day = birth == null ? null : formatLocalDay(birth);
    return [
      row.isFemale ? l10n.feGirl : l10n.feBoy,
      if (age != null) l10n.feAge(age),
      if (day != null)
        row.isFemale ? l10n.feBornFemale(day) : l10n.feBornMale(day),
    ].join(' · ');
  }

  static String classroom(FirstEnrollmentRow row, AppLocalizations l10n) =>
      row.classroomName ?? row.levelName ?? l10n.feNoClassroom;

  /// L'étape où le brouillon reprendra (« étape 4/6 ») et son nom
  /// (« Tuteurs »). Une première inscription reprend dans l'assistant v2.2
  /// (six écrans) ; une réinscription garde le parcours v1.
  static (int, int, String) draftStep(
    FirstEnrollmentRow row,
    AppLocalizations l10n,
  ) {
    if (row.enrollmentType == EnrollmentType.newEnrollment.apiValue) {
      final screen = AssistantScreen.resumeAfter(row.draftStage);
      return (screen.number, AssistantScreen.values.length, screen.label(l10n));
    }
    final step = EnrollmentWizardStepX.resumeAfter(row.draftStage);
    final label = switch (step) {
      EnrollmentWizardStep.personalInfo => l10n.wizardStepShortPersonal,
      EnrollmentWizardStep.address => l10n.wizardStepShortAddress,
      EnrollmentWizardStep.previousAcademic => l10n.wizardStepShortPrevious,
      EnrollmentWizardStep.targetAcademic => l10n.wizardStepShortTarget,
      EnrollmentWizardStep.guardian => l10n.wizardStepShortGuardian,
      EnrollmentWizardStep.attachments => l10n.attachmentsStepTitle,
      EnrollmentWizardStep.studentCharges => l10n.wizardStepShortCharges,
      EnrollmentWizardStep.summary => l10n.wizardStepShortSummary,
    };
    return (step.index + 1, EnrollmentWizardStep.values.length, label);
  }

  /// « commencé aujourd'hui / hier / il y a n jours ».
  static String? started(
    FirstEnrollmentRow row,
    DateTime today,
    AppLocalizations l10n,
  ) {
    final started = row.draftStartedAt;
    if (started == null) return null;
    final at = SchoolTime.wallClock(started);
    final day = DateTime(at.year, at.month, at.day);
    final days = DateTime(
      today.year,
      today.month,
      today.day,
    ).difference(day).inDays;
    if (days <= 0) return l10n.feStartedToday;
    if (days == 1) return l10n.feStartedYesterday;
    return l10n.feStartedDaysAgo(days);
  }
}
