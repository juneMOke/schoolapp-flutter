import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/formatters/long_date_format.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_overview.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_points.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La part de la teinte dans la pastille d'icône d'un point.
const int insTdbPointSoftPercent = 12;

/// Rouge, ocre, bleu (R4) : les sens partagés des tableaux de bord.
Color insTdbTone(InsTdbUrgency urgency) => switch (urgency) {
  InsTdbUrgency.red => DashboardSense.manquant,
  InsTdbUrgency.ocre => DashboardSense.attente,
  InsTdbUrgency.blue => DashboardSense.attendu,
};

/// Le remplissage d'une barre : l'ambre de surface tient la place de
/// l'ocre, gardé pour les chiffres (maquette, cartes « ce qui manque »).
Color insTdbBarTone(InsTdbUrgency urgency) =>
    urgency == InsTdbUrgency.ocre ? AppColors.warning : insTdbTone(urgency);

Color insTdbToneSoft(InsTdbUrgency urgency) =>
    DashboardTones.teinte(insTdbTone(urgency), insTdbPointSoftPercent);

/// Ce qu'un point dit (§7) : phrase en gras, détail, action, icône.
class InsTdbPointLook {
  final String title;
  final String detail;
  final String action;
  final IconData icon;

  const InsTdbPointLook({
    required this.title,
    required this.detail,
    required this.action,
    required this.icon,
  });

  factory InsTdbPointLook.of(
    InsTdbPoint point,
    ToProcess toProcess,
    AppLocalizations l10n,
  ) {
    final n = point.count;
    final shown = formatCount(n);
    switch (point.kind) {
      case InsTdbPointKind.noGuardian:
        return InsTdbPointLook(
          title: l10n.insTdbPointNoGuardian(n, shown),
          detail: l10n.insTdbPointNoGuardianDetail,
          action: l10n.insTdbSeeStudents,
          icon: Icons.person_off_outlined,
        );
      case InsTdbPointKind.reenrollment:
        final due = toProcess.reenrollment!;
        final deadline = DateTime.tryParse(due.deadline ?? '');
        final days = due.daysToDeadline;
        return InsTdbPointLook(
          title: l10n.insTdbPointReenrollment(
            n,
            shown,
            due.previousAcademicYearName,
          ),
          detail: deadline == null || days == null
              ? l10n.insTdbPointReenrollmentNoDate
              : l10n.insTdbPointReenrollmentDetail(
                  formatLongDay(deadline, l10n),
                  days,
                ),
          action: l10n.insTdbSeeReenrollment,
          icon: Icons.schedule,
        );
      case InsTdbPointKind.incomplete:
        return InsTdbPointLook(
          title: l10n.insTdbPointIncomplete(n, shown),
          detail: l10n.insTdbPointIncompleteDetail(
            missingInline(toProcess.missing, l10n),
          ),
          action: l10n.insTdbSeeFiles,
          icon: Icons.error_outline,
        );
      case InsTdbPointKind.drafts:
        return InsTdbPointLook(
          title: l10n.insTdbPointDrafts(n, shown),
          detail: l10n.insTdbPointDraftsDetail,
          action: l10n.insTdbSeeDrafts,
          icon: Icons.edit_outlined,
        );
      case InsTdbPointKind.arrears:
        final arrears = toProcess.arrears!;
        return InsTdbPointLook(
          title: l10n.insTdbPointArrears(
            n,
            shown,
            toProcess.reenrollment?.previousAcademicYearName ??
                l10n.insTdbLastYear,
          ),
          detail: l10n.insTdbPointArrearsDetail(
            arrears.totals.withoutZeros.entries
                .map(MoneyFormat.compact)
                .join(' · '),
          ),
          action: l10n.insTdbSeeStudents,
          icon: Icons.toll_outlined,
        );
      case InsTdbPointKind.deactivated:
        return InsTdbPointLook(
          title: l10n.insTdbPointDeactivated(n, shown),
          detail: l10n.insTdbPointDeactivatedDetail,
          action: l10n.insTdbSeeStudents,
          icon: Icons.person_remove_outlined,
        );
    }
  }

  /// « tuteur (21), adresse (36), … » : les motifs non vides, dans l'ordre
  /// servi.
  static String missingInline(
    List<MissingCount> missing,
    AppLocalizations l10n,
  ) => missing
      .where((m) => m.count > 0)
      .map(
        (m) =>
            l10n.insTdbGapInline(gapInline(m.gap, l10n), formatCount(m.count)),
      )
      .join(', ');

  static String gapInline(DossierGap gap, AppLocalizations l10n) =>
      switch (gap) {
        DossierGap.guardian => l10n.insTdbGapGuardianInline,
        DossierGap.address => l10n.insTdbGapAddressInline,
        DossierGap.previousYear => l10n.insTdbGapPreviousYearInline,
        DossierGap.firstName => l10n.insTdbGapFirstNameInline,
        DossierGap.birthDate => l10n.insTdbGapBirthDateInline,
        DossierGap.birthPlace => l10n.insTdbGapBirthPlaceInline,
        DossierGap.nationality => l10n.insTdbGapNationalityInline,
      };
}

/// Une carte de « Ce qui manque, en détail » : libellé, aide, icône.
({String label, String hint, IconData icon}) insTdbGapLook(
  DossierGap gap,
  AppLocalizations l10n,
) => switch (gap) {
  DossierGap.guardian => (
    label: l10n.insTdbGapGuardian,
    hint: l10n.insTdbGapGuardianHint,
    icon: Icons.person_off_outlined,
  ),
  DossierGap.address => (
    label: l10n.insTdbGapAddress,
    hint: l10n.insTdbGapAddressHint,
    icon: Icons.place_outlined,
  ),
  DossierGap.previousYear => (
    label: l10n.insTdbGapPreviousYear,
    hint: l10n.insTdbGapPreviousYearHint,
    icon: Icons.history,
  ),
  DossierGap.firstName => (
    label: l10n.insTdbGapFirstName,
    hint: l10n.insTdbGapFirstNameHint,
    icon: Icons.person_outline,
  ),
  DossierGap.birthDate => (
    label: l10n.insTdbGapBirthDate,
    hint: l10n.insTdbGapBirthDateHint,
    icon: Icons.cake_outlined,
  ),
  DossierGap.birthPlace => (
    label: l10n.insTdbGapBirthPlace,
    hint: l10n.insTdbGapBirthPlaceHint,
    icon: Icons.place_outlined,
  ),
  DossierGap.nationality => (
    label: l10n.insTdbGapNationality,
    hint: l10n.insTdbGapNationalityHint,
    icon: Icons.flag_outlined,
  ),
};
