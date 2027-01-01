import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_classes_table.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les colonnes chiffrées du tableau, après la pyramide (R6). Arriérés
/// seulement quand le serveur les sert (§6).
enum InsTdbCountColumn {
  total,
  newStudents,
  formerStudents,
  incomplete,
  withoutGuardian,
  arrears;

  static List<InsTdbCountColumn> of({required bool arrears}) => [
    for (final c in values)
      if (c != InsTdbCountColumn.arrears || arrears) c,
  ];

  String label(AppLocalizations l10n) => switch (this) {
    total => l10n.insTdbColTotal,
    newStudents => l10n.insTdbColNew,
    formerStudents => l10n.insTdbColFormer,
    incomplete => l10n.insTdbColIncomplete,
    withoutGuardian => l10n.insTdbColNoGuardian,
    arrears => l10n.insTdbColArrears,
  };

  int? valueOf(RowCounts c) => switch (this) {
    total => c.total,
    newStudents => c.newStudents,
    formerStudents => c.formerStudents,
    incomplete => c.incomplete,
    withoutGuardian => c.withoutGuardian,
    arrears => c.arrears,
  };

  /// L'encre d'un nombre : ocre pour ce qui reste à compléter, rouge pour
  /// ce qui manque (R4) ; les autres à l'encre du texte.
  Color ink() => switch (this) {
    incomplete => AppColors.warningInk,
    withoutGuardian ||
    arrears => DashboardTones.entete(DashboardSense.manquant),
    _ => AppColors.textPrimary,
  };
}

/// Les filles en framboise, les garçons en bleu ardoise (§4.5 C).
const Color insTdbGirlsColor = AppColors.enrollmentStatsFemale;
const Color insTdbBoysColor = AppColors.bleuArdoise;

/// Un nombre du tableau : « — » gris clair pour un zéro (A6).
class InsTdbCountCell extends StatelessWidget {
  final int? value;
  final Color ink;
  final bool strong;
  final double size;

  const InsTdbCountCell({
    super.key,
    required this.value,
    required this.ink,
    this.strong = false,
    this.size = AppDimensions.insTdbCellNumber,
  });

  @override
  Widget build(BuildContext context) {
    final v = value ?? 0;
    final zero = v == 0;
    return Text(
      zero ? AppLocalizations.of(context)!.insTdbNone : formatCount(v),
      maxLines: 1,
      softWrap: false,
      textAlign: TextAlign.center,
      style: AppTextStyles.body.copyWith(
        fontSize: size,
        color: zero ? AppColors.textMuted : ink,
        fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
        fontFeatures: AppTextStyles.tabularFigures,
      ),
    );
  }
}
