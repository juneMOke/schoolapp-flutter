import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_input.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_state.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_focus.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_units.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_labels.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_inputs.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les largeurs fixes d'une ligne de la grille ; l'élève et la barre se
/// partagent le reste.
class CoteCourseRowWidths {
  final double number;
  final double input;
  final double result;
  final double status;
  final double height;

  /// La colonne « Note / maximum » (absente sous 1100, §4.1).
  final bool bar;

  const CoteCourseRowWidths._(
    this.number,
    this.input,
    this.result,
    this.status,
    this.height,
    this.bar,
  );

  factory CoteCourseRowWidths.of(double scale, {required bool bar}) =>
      CoteCourseRowWidths._(
        AppDimensions.coteCourseNumber * scale,
        (AppDimensions.coteCourseCellWidth + AppSpacing.sm) * scale,
        AppDimensions.coteCourseResult * scale,
        AppDimensions.coteCourseStatus * scale,
        AppDimensions.coteCourseRow * scale,
        bar,
      );
}

const _studentFlex = 3;
const _barFlex = 2;

/// L'en-tête de la grille : Élève, « P3 · sur 20 », Note / maximum, État.
class CoteCourseHeaderRow extends StatelessWidget {
  final CoteSaisieReady state;
  final CoteCours cours;
  final CoteCourseUnit unit;
  final CoteCourseRowWidths widths;

  const CoteCourseHeaderRow({
    super.key,
    required this.state,
    required this.cours,
    required this.unit,
    required this.widths,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = AppTypography.labelMedium.copyWith(
      color: AppColors.textSecondary,
      fontWeight: FontWeight.w600,
    );
    Text cell(String text, {TextAlign align = TextAlign.start}) => Text(
      text,
      textAlign: align,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
    return Container(
      color: AppColors.coteGridHeader,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + AppSpacing.xs,
      ),
      child: Row(
        children: [
          Expanded(flex: _studentFlex, child: cell(l10n.coteCourseColStudent)),
          for (final column in unit.inputsOf(cours))
            SizedBox(
              width: widths.input,
              child: Tooltip(
                message: CoteLabels.columnLong(l10n, state.classe, column),
                child: cell(
                  l10n.coteCourseColNote(
                    CoteLabels.courseColumn(l10n, state.classe, column),
                    column.maxFor(cours),
                  ),
                  align: TextAlign.center,
                ),
              ),
            ),
          if (unit.result != null)
            SizedBox(
              width: widths.result,
              child: cell(l10n.coteCourseColResult, align: TextAlign.center),
            ),
          const SizedBox(width: AppSpacing.md),
          if (widths.bar)
            Expanded(flex: _barFlex, child: cell(l10n.coteCourseColBar)),
          SizedBox(
            width: widths.status,
            child: cell(l10n.coteCourseColStatus, align: TextAlign.end),
          ),
        ],
      ),
    );
  }
}

/// Une ligne de la grille (D6) : n°, avatar, l'élève, sa case, la barre
/// note / maximum (le trait marque la moitié) et l'état (D7). La barre
/// s'allonge à la frappe ; hors barème, la ligne dit « note de 0 à 20 ».
class CoteCourseRowView extends StatelessWidget {
  final CoteSaisieReady state;
  final CoteCours cours;
  final CoteCourseUnit unit;
  final CoteEleve eleve;
  final int number;
  final CoteCourseEntry row;
  final CoteCourseFocus focus;
  final CoteCourseRowWidths widths;
  final bool zebra;

  const CoteCourseRowView({
    super.key,
    required this.state,
    required this.cours,
    required this.unit,
    required this.eleve,
    required this.number,
    required this.row,
    required this.focus,
    required this.widths,
    required this.zebra,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final invalid = row.status == CoteRowStatus.invalid;
    final centis = row.centis;
    return Container(
      constraints: BoxConstraints(minHeight: widths.height),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      decoration: BoxDecoration(
        color: zebra ? AppColors.coteGridZebra : AppColors.surfaceRaised,
        border: const Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: _studentFlex,
            child: Row(
              children: [
                SizedBox(
                  width: widths.number,
                  child: Text(
                    '$number',
                    textAlign: TextAlign.end,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textMuted,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                PersonAvatar(
                  firstName: eleve.firstName,
                  lastName: eleve.lastName,
                  personId: eleve.studentId,
                  size: AvatarSize.md,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: CoteStudentName(
                    eleve: eleve,
                    rangeHint: invalid
                        ? l10n.coteCourseRangeHint(row.maxCentis ~/ 100)
                        : null,
                  ),
                ),
              ],
            ),
          ),
          for (final column in unit.inputsOf(cours))
            SizedBox(
              width: widths.input,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: AppSpacing.sm,
                ),
                child: CoteCourseInput(
                  state: state,
                  cours: cours,
                  column: column,
                  eleve: eleve,
                  focus: focus,
                  height: AppDimensions.coteCourseCellHeight,
                ),
              ),
            ),
          if (unit.result != null)
            SizedBox(
              width: widths.result,
              child: Text(
                centis == null ? '—' : formatCentis(centis),
                textAlign: TextAlign.center,
                style: AppTypography.labelLarge.copyWith(
                  color: centis == null
                      ? AppColors.textMuted
                      : AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          const SizedBox(width: AppSpacing.md),
          if (widths.bar)
            Expanded(
              flex: _barFlex,
              child: CoteCourseRowBar(row: row),
            ),
          SizedBox(
            width: widths.status,
            child: CoteCourseRowStatus(row: row),
          ),
        ],
      ),
    );
  }
}

/// Le nom (Nom Post-nom en gras, le prénom dessous) ; hors barème, la
/// plage permise s'y ajoute en rouge.
class CoteStudentName extends StatelessWidget {
  final CoteEleve eleve;
  final String? rangeHint;

  const CoteStudentName({super.key, required this.eleve, this.rangeHint});

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        [
          eleve.lastName,
          eleve.middleName,
        ].where((p) => p != null && p.trim().isNotEmpty).join(' '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.labelLarge.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      Text.rich(
        TextSpan(
          text: eleve.firstName,
          children: [
            if (rangeHint != null)
              TextSpan(
                text: ' · $rangeHint',
                style: const TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
      ),
    ],
  );
}

/// La barre note / maximum : verte dès la moitié, corail en dessous, ambre
/// pour une ligne partielle ; le trait marque la moitié.
class CoteCourseRowBar extends StatelessWidget {
  final CoteCourseEntry row;

  const CoteCourseRowBar({super.key, required this.row});

  @override
  Widget build(BuildContext context) {
    final percent = row.percent;
    final color = row.status == CoteRowStatus.partial
        ? AppColors.warning
        : percent != null && percent * 2 < 100
        ? AppColors.rtbFail
        : AppColors.rtbGood;
    return ResultsGauge(
      percent: row.status == CoteRowStatus.invalid ? 0 : (percent ?? 0),
      color: color,
      height: AppDimensions.coteCourseBar,
      marker: 50,
    );
  }
}

/// L'état d'une ligne (D7) : Saisie, À saisir, Hors barème ou Partielle.
class CoteCourseRowStatus extends StatelessWidget {
  final CoteCourseEntry row;

  const CoteCourseRowStatus({super.key, required this.row});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (label, ink) = switch (row.status) {
      CoteRowStatus.complete => (
        l10n.coteCourseStateEntered,
        AppColors.vertSavane,
      ),
      CoteRowStatus.partial => (l10n.coteRowPartial, AppColors.warningInk),
      CoteRowStatus.empty => (l10n.coteRowEmpty, AppColors.textMuted),
      CoteRowStatus.invalid => (l10n.coteCourseStateInvalid, AppColors.error),
    };
    return Text(
      label,
      textAlign: TextAlign.end,
      style: AppTypography.labelMedium.copyWith(
        color: ink,
        fontWeight: row.status == CoteRowStatus.invalid
            ? FontWeight.w700
            : FontWeight.w500,
      ),
    );
  }
}
