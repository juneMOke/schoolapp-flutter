import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_detail.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Lecture de la règle R3 sur un dossier ouvert dans l'assistant.
///
/// L'adresse se lit sur les colonnes `municipality` / `neighborhood`, comme
/// la liste et le serveur : un ancien dossier dont le quartier ne vit que
/// dans le préfixe d'`address` compte comme à compléter, des deux côtés.
extension EnrollmentDetailCompleteness on EnrollmentDetail {
  List<DossierGap> get dossierGaps {
    final school = enrollmentDetail;
    return DossierCompleteness.missing(
      DossierCompletenessInput(
        firstName: studentDetail.firstName,
        dateOfBirth: studentDetail.dateOfBirth,
        birthPlace: studentDetail.birthPlace,
        nationality: studentDetail.nationality,
        municipality: studentDetail.municipality,
        neighborhood: studentDetail.neighborhood,
        previousYearValues: [
          school.previousSchoolName,
          school.previousAcademicYear,
          school.previousSchoolLevelGroup,
          school.previousSchoolLevel,
          school.previousSchoolLevelId,
          school.previousRate,
          school.previousRank,
          school.validatedPreviousYear,
        ],
        // R11 : principal et secondaires comptent tous pour R3.
        guardianPhones: [for (final parent in parentDetails) parent.allPhones],
        firstSchooling: school.firstSchooling,
      ),
    );
  }
}

/// Libellés des manques, dans l'ordre de la règle.
abstract final class DossierGapLabels {
  static String of(AppLocalizations l10n, DossierGap gap) => switch (gap) {
    DossierGap.firstName => l10n.dossierGapFirstName,
    DossierGap.birthDate => l10n.dossierGapBirthDate,
    DossierGap.birthPlace => l10n.dossierGapBirthPlace,
    DossierGap.nationality => l10n.dossierGapNationality,
    DossierGap.address => l10n.dossierGapAddress,
    DossierGap.previousYear => l10n.dossierGapPreviousYear,
    DossierGap.guardian => l10n.dossierGapGuardian,
  };

  /// « Tuteur, Adresse » — liste lisible des manques.
  static String join(AppLocalizations l10n, List<DossierGap> gaps) =>
      gaps.map((gap) => of(l10n, gap)).join(', ');
}
