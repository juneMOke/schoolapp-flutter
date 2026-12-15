import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/reenrollment_overview.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/reenrollment/ins_tdb_re_look.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

const int _toneSoftPercent = 12;

/// Où en sont les anciens élèves : Attendus, Réinscrits, Pas encore
/// réinscrits (Non réinscrits après l'échéance), Ajournés ; chaque barre
/// sur les attendus.
class InsTdbReSituationsPanel extends StatelessWidget {
  final ReenrollmentOverview overview;
  final bool compact;

  const InsTdbReSituationsPanel({
    super.key,
    required this.overview,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final o = overview;
    final c = o.counts;
    const tone = AppColors.bleuProfond;
    final rows = [
      (
        l10n.insTdbReExpected,
        l10n.insTdbReExpectedHint(o.previousAcademicYearName),
        c.expected,
        AppColors.bleuProfond,
      ),
      (
        l10n.insTdbReReenrolled,
        l10n.insTdbReReenrolledHint(o.ratePercent),
        c.reenrolled,
        AppColors.vertSavane,
      ),
      if (o.deadlinePassed)
        (
          l10n.insTdbReNotReenrolled,
          l10n.insTdbReToChaseHint,
          c.notReenrolled,
          AppColors.error,
        )
      else
        (
          l10n.insTdbRePending,
          l10n.insTdbReToChaseHint,
          c.pending,
          AppColors.insOcre,
        ),
      (
        l10n.insTdbReAdjourned,
        l10n.insTdbReAdjournedHint,
        c.adjourned,
        AppColors.textSecondary,
      ),
    ];
    return ResultsPanel(
      icon: Icons.layers_outlined,
      tone: tone,
      toneSoft: DashboardTones.teinte(tone, _toneSoftPercent),
      title: l10n.insTdbReSituationsTitle,
      subtitle: l10n.insTdbReSituationsSubtitle,
      child: Column(
        children: [
          for (final (label, hint, count, color) in rows)
            _Situation(
              label: label,
              hint: hint,
              count: count,
              of: c.expected,
              color: color,
              compact: compact,
            ),
        ],
      ),
    );
  }
}

class _Situation extends StatelessWidget {
  final String label;
  final String hint;
  final int count;
  final int of;
  final Color color;
  final bool compact;

  const _Situation({
    required this.label,
    required this.hint,
    required this.count,
    required this.of,
    required this.color,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.bodyStrong.copyWith(
            fontSize: AppDimensions.insTdbPointText,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          hint,
          style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
        ),
      ],
    );
    final bar = ResultsGauge(
      percent: of == 0 ? 0 : (count / of).clamp(0, 1) * 100,
      color: insTdbReBarColor(color),
      track: AppColors.insTdbBarTrack,
      height: AppDimensions.insTdbReBar,
    );
    final figure = Align(
      alignment: AlignmentDirectional.centerEnd,
      child: ResultsCount(
        value: count.toDouble(),
        format: formatCount,
        style: AppTextStyles.bodyStrong.copyWith(
          fontSize: AppDimensions.insTdbCycleTotal,
          color: color,
          fontFeatures: AppTextStyles.tabularFigures,
        ),
      ),
    );
    return Semantics(
      label: '$label, $hint : ${formatCount(count)}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: compact
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: words),
                      const SizedBox(width: AppSpacing.md),
                      figure,
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  bar,
                ],
              )
            : Row(
                children: [
                  SizedBox(
                    width: AppDimensions.insTdbReSituationLabel,
                    child: words,
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(child: bar),
                  const SizedBox(width: AppSpacing.lg),
                  SizedBox(width: AppDimensions.insTdbColNumber, child: figure),
                ],
              ),
      ),
    );
  }
}
