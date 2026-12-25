import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_input.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_save_cubit.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_sheet_data.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_mark.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/workspace/cote_save_status_indicator.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La barre du cours, collée en haut pendant la saisie (R5) : où il en est, sa
/// moyenne, la plus haute, la plus basse, combien sous la moitié, ce qui est à
/// corriger, et l'enregistrement.
class CoteCourseBar extends StatelessWidget {
  final CoteCourseSheetData data;

  /// Téléphone : Moyenne et Sous la moitié seulement, l'enregistrement en
  /// icône.
  final bool compact;

  const CoteCourseBar({super.key, required this.data, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final summary = data.summary;
    final students = data.eleves.length;
    final average = summary.averagePercent;
    final alerts = data.checks.alerts(summary);
    final head = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CoteCourseMark(
          key: ValueKey(data.replayKey),
          fraction: students == 0 ? 0 : summary.complete / students,
          complete: data.complete,
          invalid: summary.invalid > 0,
          size: AppDimensions.coteBarMark,
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(child: _title(l10n, students)),
      ],
    );
    final figures = [
      if (average != null) ...[
        _Figure(
          label: l10n.coteRibbonAverage,
          ink: AppColors.bleuArdoise,
          value: ResultsCount(
            value: average,
            format: (v) =>
                l10n.coteBandPercent('${v < 50 ? v.floor() : v.round()}'),
            style: _valueStyle.copyWith(color: AppColors.bleuArdoise),
          ),
        ),
        if (!compact) ...[
          _Figure(
            label: l10n.coteRibbonHigh,
            ink: AppColors.vertSavane,
            text: formatCentis(summary.bestCentis!),
          ),
          _Figure(
            label: l10n.coteRibbonLow,
            ink: AppColors.error,
            text: formatCentis(summary.lowestCentis!),
          ),
        ],
        if (compact) const _Rule(),
        _Figure(
          label: l10n.coteRibbonBelow,
          ink: summary.below > 0 ? AppColors.warningInk : AppColors.textMutedAa,
          text: '${summary.below}',
        ),
      ],
      if (summary.invalid > 0)
        _Flag(
          icon: Icons.highlight_off_rounded,
          label: l10n.coteCourseInvalidCount(summary.invalid),
          ink: AppColors.error,
          surface: AppColors.coteInvalidSurface,
        ),
      if (alerts > 0)
        _Flag(
          icon: Icons.warning_amber_rounded,
          label: l10n.coteCourseCheckCount(alerts),
          ink: AppColors.warningInk,
          surface: AppColors.coteBelowSoft,
        ),
    ];
    final save = BlocBuilder<CoteSaveCubit, CoteSaveStatus>(
      builder: (context, status) => CoteSaveStatusIndicator(
        status: status,
        iconOnly: compact,
        announce: false,
        onRetry: context.read<CoteSaveCubit>().retry,
      ),
    );
    final wrap = Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: figures,
    );
    return Container(
      decoration: BoxDecoration(
        color: AppColors.coteRibbonSurface,
        borderRadius: BorderRadius.circular(AppDimensions.coteCardRadius),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.coteRibbonShadow,
            blurRadius: AppDimensions.coteRibbonBlur,
            offset: Offset(0, AppDimensions.coteRibbonShadowY),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= AppBreakpoints.coteBarOneLineMin) {
            return Row(
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: max(
                      AppDimensions.coteBarTitleMax,
                      constraints.maxWidth * AppDimensions.coteBarTitleShare,
                    ),
                  ),
                  child: head,
                ),
                const SizedBox(width: AppSpacing.sm),
                if (figures.isNotEmpty) const _Rule(),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: wrap),
                const SizedBox(width: AppSpacing.sm),
                Flexible(flex: 0, child: save),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (compact)
                Row(
                  children: [
                    Expanded(child: head),
                    save,
                  ],
                )
              else
                head,
              if (figures.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                wrap,
              ],
              if (!compact) ...[const SizedBox(height: AppSpacing.sm), save],
            ],
          );
        },
      ),
    );
  }

  Widget _title(AppLocalizations l10n, int students) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        data.cours.branche,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.coteBarTitle.copyWith(
          color: AppColors.bleuProfond,
        ),
      ),
      Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '${data.summary.complete} ',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            TextSpan(
              text: data.isExam
                  ? l10n.coteBarEnteredExam(students, data.max)
                  : l10n.coteBarEntered(students, data.max),
            ),
          ],
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.labelMedium.copyWith(
          color: AppColors.textSecondary,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    ],
  );
}

final _valueStyle = AppTypography.titleMedium.copyWith(
  fontWeight: FontWeight.w700,
  fontFeatures: const [FontFeature.tabularFigures()],
);

/// « Moyenne 60 % ».
class _Figure extends StatelessWidget {
  final String label;
  final Color ink;
  final String? text;
  final Widget? value;

  const _Figure({
    required this.label,
    required this.ink,
    this.text,
    this.value,
  });

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          label,
          style: AppTypography.labelMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(width: AppSpacing.tight),
        value ?? Text(text!, style: _valueStyle.copyWith(color: ink)),
      ],
    ),
  );
}

/// « 1 hors barème », « 1 à vérifier ».
class _Flag extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color ink;
  final Color surface;

  const _Flag({
    required this.icon,
    required this.label,
    required this.ink,
    required this.surface,
  });

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: surface,
      borderRadius: AppRadius.brPill,
      border: Border.all(
        color: ink.withValues(alpha: AppDimensions.coteFlagBorderAlpha),
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.tight,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppDimensions.coteInlineIconSize, color: ink),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              label,
              style: AppTypography.labelMedium.copyWith(
                color: ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Rule extends StatelessWidget {
  const _Rule();

  @override
  Widget build(BuildContext context) => const SizedBox(
    height: AppDimensions.coteRibbonDivider,
    child: VerticalDivider(width: 1, color: AppColors.border),
  );
}
