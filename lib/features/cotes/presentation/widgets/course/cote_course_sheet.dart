import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/results/results_sticky.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_min_width_scroll.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_state.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_focus.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_units.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_card.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_complete.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_ribbon.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_row.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La disposition de la fiche, prise par la vue sur la largeur de contenu.
enum CoteSheetLayout {
  /// Téléphone : ruban sur deux lignes, une carte par élève.
  cards,

  /// Tablette : ruban collant, grille sans « Note / maximum ».
  gridNarrow,

  /// Ruban collant, toutes les colonnes.
  grid,

  /// Trois colonnes : la colonne « En direct » remplace le ruban.
  gridLive,
}

/// La fiche d'un cours pour une étape (§4.4) : en-tête, ruban des
/// statistiques, aide à la frappe, message « cours complet », puis la grille.
/// À chaque cours, les lignes arrivent en cascade et les barres se
/// remplissent ; pendant la frappe, rien ne rejoue.
class CoteCourseSheet extends StatelessWidget {
  final CoteSaisieReady state;
  final CoteCours cours;
  final CoteCourseUnit unit;

  /// « 3ème période ».
  final String stepName;
  final CoteCourseFocus focus;
  final CoteCourseSummary summary;
  final CoteSheetLayout layout;

  /// Le prochain cours incomplet de l'étape (S13) ; `null` : tous saisis.
  final CoteCours? next;
  final VoidCallback onNextEmpty;
  final VoidCallback onGoNext;

  const CoteCourseSheet({
    super.key,
    required this.state,
    required this.cours,
    required this.unit,
    required this.stepName,
    required this.focus,
    required this.summary,
    required this.layout,
    required this.next,
    required this.onNextEmpty,
    required this.onGoNext,
  });

  String get _replayKey => '${cours.coursId}|${unit.id}';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final students = state.eleves.length;
    final firstEmpty = state.eleves
        .where(
          (e) => summary.rows[e.studentId]?.status != CoteRowStatus.complete,
        )
        .firstOrNull;
    final complete =
        students > 0 && summary.complete == students && summary.invalid == 0;
    final ribbon = layout == CoteSheetLayout.gridLive
        ? null
        : CoteCourseRibbon(
            summary: summary,
            students: students,
            replayKey: _replayKey,
          );
    Widget content(BuildContext context, Widget? slot) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Head(
          title: l10n.coteCourseSheetHead(cours.branche, stepName),
          subtitle: l10n.coteCourseSheetSub(
            unit.head.maxFor(cours),
            summary.complete,
            students,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        const Divider(height: 1, color: AppColors.border),
        const SizedBox(height: AppSpacing.md),
        if (slot != null) ...[slot, const SizedBox(height: AppSpacing.md)],
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          children: [
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: l10n.coteCourseHelpLead),
                  TextSpan(
                    text: l10n.coteCourseHelpKey,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextSpan(text: l10n.coteCourseHelpTail),
                ],
              ),
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            if (firstEmpty != null)
              OutlinedButton.icon(
                onPressed: onNextEmpty,
                icon: const Icon(Icons.skip_next_outlined),
                label: Text(l10n.coteCourseNextEmptyShort(firstEmpty.lastName)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.bleuProfond,
                  minimumSize: const Size(0, AppDimensions.minTouchTarget),
                  side: const BorderSide(color: AppColors.rtbOutlineButton),
                  shape: const StadiumBorder(),
                  textStyle: AppTypography.labelLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        AnimatedSize(
          duration: AppMotion.layout,
          curve: AppMotion.outCurve,
          alignment: Alignment.topCenter,
          child: complete
              ? Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: CoteCourseComplete(
                    branche: cours.branche,
                    stepName: stepName,
                    next: next,
                    onGoNext: onGoNext,
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
        const SizedBox(height: AppSpacing.md),
        if (layout == CoteSheetLayout.cards) _cards() else _grid(context),
      ],
    );
    final body = ribbon == null
        ? content(context, null)
        : ResultsStickyFrame(
            top: AppSpacing.sm,
            sticky: ribbon,
            builder: content,
          );
    return Container(
      decoration: ResultsPanel.decoration(
        radius: AppDimensions.rtbBannerRadius,
      ),
      padding: EdgeInsets.all(
        layout == CoteSheetLayout.cards ? AppSpacing.md : AppSpacing.lg,
      ),
      child: body,
    );
  }

  Widget _grid(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final widths = CoteCourseRowWidths.of(
      scale,
      bar: layout != CoteSheetLayout.gridNarrow,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimensions.coteCourseCellRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimensions.coteCourseCellRadius),
        child: EteeloMinWidthScroll(
          minWidth: AppDimensions.coteCourseSheetMinWidth * scale,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CoteCourseHeaderRow(
                state: state,
                cours: cours,
                unit: unit,
                widths: widths,
              ),
              for (final (i, eleve) in state.eleves.indexed)
                ResultsCascade(
                  key: ValueKey('$_replayKey|${eleve.studentId}'),
                  index: i,
                  stagger: AppMotion.gridStagger,
                  child: CoteCourseRowView(
                    state: state,
                    cours: cours,
                    unit: unit,
                    eleve: eleve,
                    number: i + 1,
                    row: summary.rows[eleve.studentId]!,
                    focus: focus,
                    widths: widths,
                    zebra: i.isOdd,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cards() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, eleve) in state.eleves.indexed)
        ResultsCascade(
          key: ValueKey('$_replayKey|${eleve.studentId}'),
          index: i,
          stagger: AppMotion.gridStagger,
          child: Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: CoteCourseCard(
              state: state,
              cours: cours,
              unit: unit,
              eleve: eleve,
              row: summary.rows[eleve.studentId]!,
              focus: focus,
            ),
          ),
        ),
    ],
  );
}

class _Head extends StatelessWidget {
  final String title;
  final String subtitle;

  const _Head({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: AppDimensions.coteListIconTile,
        height: AppDimensions.coteListIconTile,
        decoration: BoxDecoration(
          color: AppColors.bleuArdoiseSoft,
          borderRadius: BorderRadius.circular(AppDimensions.coteListIconRadius),
          border: Border.all(color: AppColors.border),
        ),
        child: const Icon(
          Icons.edit_outlined,
          size: AppDimensions.detailMiniIconSize,
          color: AppColors.bleuProfond,
        ),
      ),
      const SizedBox(width: AppSpacing.md),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: AppTypography.titleSmall.copyWith(
                color: AppColors.bleuProfond,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              subtitle,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
