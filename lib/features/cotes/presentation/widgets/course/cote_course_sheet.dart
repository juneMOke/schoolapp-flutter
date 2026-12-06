import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_min_width_scroll.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/listing_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_state.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_focus.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_units.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_labels.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_row.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La fiche d'un cours pour une étape : un élève par ligne, ses notes à
/// saisir, la moyenne de l'étape qui se calcule à la frappe, et où il en est.
class CoteCourseSheet extends StatelessWidget {
  final CoteSaisieReady state;
  final CoteCours cours;
  final CoteCourseUnit unit;
  final CoteCourseFocus focus;
  final CoteCourseSummary summary;
  final VoidCallback onNextEmpty;
  final VoidCallback onNextCourse;

  const CoteCourseSheet({
    super.key,
    required this.state,
    required this.cours,
    required this.unit,
    required this.focus,
    required this.summary,
    required this.onNextEmpty,
    required this.onNextCourse,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tone = ListingTones.table;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final widths = CoteCourseRowWidths.of(unit, scale);
    final firstEmpty = state.eleves
        .where(
          (e) => switch (summary.rows[e.studentId]?.status) {
            CoteRowStatus.complete => false,
            _ => true,
          },
        )
        .firstOrNull;
    final unitName = CoteLabels.unitShort(l10n, state.classe, unit.head);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brCard,
        border: Border.all(color: tone.border),
      ),
      child: ClipRRect(
        borderRadius: AppRadius.brCard,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: AppSpacing.cardPadding,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.sm,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.coteCourseSheetMax(unit.head.maxFor(cours)),
                        style: AppTypography.labelCaps.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.coteCourseSheetTitle(cours.branche, unitName),
                        style: AppTypography.titleMedium.copyWith(
                          color: AppColors.bleuProfond,
                        ),
                      ),
                    ],
                  ),
                  EteeloButton.secondary(
                    label: firstEmpty == null
                        ? l10n.coteCourseNextBranch
                        : l10n.coteCourseNextEmpty(firstEmpty.lastName),
                    icon: firstEmpty == null
                        ? Icons.arrow_forward_rounded
                        : Icons.keyboard_return_rounded,
                    fullWidth: false,
                    onPressed: firstEmpty == null ? onNextCourse : onNextEmpty,
                  ),
                ],
              ),
            ),
            EteeloMinWidthScroll(
              minWidth: AppDimensions.coteCourseSheetMinWidth * scale,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CoteCourseHeaderRow(state: state, unit: unit, widths: widths),
                  for (final (i, eleve) in state.eleves.indexed)
                    CoteCourseRowView(
                      key: ValueKey(
                        '${cours.coursId}|${unit.id}|${eleve.studentId}',
                      ),
                      state: state,
                      cours: cours,
                      unit: unit,
                      eleve: eleve,
                      row: summary.rows[eleve.studentId]!,
                      focus: focus,
                      widths: widths,
                      zebra: i.isOdd,
                    ),
                ],
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: tone.border)),
              ),
              child: Padding(
                padding: AppSpacing.cardPadding,
                child: Text(
                  '${l10n.coteCourseKeys} · ${l10n.coteCourseHalfMark}',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
