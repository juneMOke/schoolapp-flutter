import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/components/status/eteelo_tone_pill.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/mark_band.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/tracked_evaluation.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/academics_notation_visuals.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/suivi_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « 13 sur 18 notes » sous sa jauge : or tant qu'il en manque, verte pleine.
class MarksGauge extends StatelessWidget {
  final int entered;
  final int expected;

  /// La jauge prend toute la largeur offerte.
  final bool wide;

  const MarksGauge({
    super.key,
    required this.entered,
    required this.expected,
    this.wide = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    // Aucune épreuve passée : rien n'est attendu, donc rien à jauger.
    if (expected == 0) return Text('—', style: style);
    return Semantics(
      label: l10n.crsEvMarksSpoken(entered, expected),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.tight,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: wide ? double.infinity : AppDimensions.crsGaugeWidth,
            ),
            child: ResultsGauge(
              percent: expected == 0 ? 0 : entered / expected * 100,
              color: entered >= expected && expected > 0
                  ? AppColors.vertSavane
                  : AppColors.orDoux,
              height: AppDimensions.crsGauge,
              roundEnd: true,
            ),
          ),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$entered ',
                  style: style.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                TextSpan(text: l10n.crsEvMarks(expected)),
              ],
            ),
            style: style,
          ),
        ],
      ),
    );
  }
}

/// Les notes d'une évaluation : sa jauge, ou les élèves attendus tant que rien
/// n'est à saisir.
class EvaluationMarksCell extends StatelessWidget {
  final TrackedEvaluation eval;
  final DateTime today;

  const EvaluationMarksCell({
    super.key,
    required this.eval,
    required this.today,
  });

  @override
  Widget build(BuildContext context) =>
      eval.marks.entered == 0 && eval.daysFrom(today) >= 0
      ? Text(
          AppLocalizations.of(context)!.crsEvExpected(eval.marks.expected),
          style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa),
        )
      : MarksGauge(entered: eval.marks.entered, expected: eval.marks.expected);
}

/// « 6,8 / 10 », ou « Pas encore ».
class EvaluationAverage extends StatelessWidget {
  final TrackedEvaluation eval;

  const EvaluationAverage({super.key, required this.eval});

  @override
  Widget build(BuildContext context) {
    final average = eval.marks.average;
    if (average == null) {
      return Text(
        AppLocalizations.of(context)!.crsEvNotYet,
        style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa),
      );
    }
    final band = MarkBand.of(average / eval.maxPoints * 100);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: SuiviLabels.points(context, average),
            style: AppTypography.titleSmall.copyWith(
              fontWeight: FontWeight.w700,
              color: SuiviLabels.band(band).ink,
            ),
          ),
          TextSpan(text: ' / ${SuiviLabels.points(context, eval.maxPoints)}'),
        ],
      ),
      style: AppTypography.bodySmall.copyWith(
        color: AppColors.textMutedAa,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}

/// « 64 % » sur sa couleur ; un tiret sans moyenne.
class PercentPill extends StatelessWidget {
  final double? percent;

  const PercentPill({super.key, required this.percent});

  @override
  Widget build(BuildContext context) {
    final value = percent;
    if (value == null) {
      return Text(
        '—',
        style: AppTypography.bodyMedium.copyWith(color: AppColors.textMutedAa),
      );
    }
    final tone = SuiviLabels.band(MarkBand.of(value));
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.chipPaddingH,
        vertical: AppDimensions.chipPaddingV,
      ),
      decoration: BoxDecoration(
        color: tone.soft,
        borderRadius: AppRadius.brPill,
        border: Border.all(color: tone.ink.withValues(alpha: 0.3)),
      ),
      child: Text(
        formatPercent(value),
        style: AppTypography.labelMedium.copyWith(
          fontWeight: FontWeight.w700,
          color: tone.ink,
        ),
      ),
    );
  }
}

/// L'état d'une évaluation, et « Dans 2 jours » si elle vient et que [timed].
class EvaluationStagePills extends StatelessWidget {
  final TrackedEvaluation eval;
  final DateTime today;
  final bool timed;

  const EvaluationStagePills({
    super.key,
    required this.eval,
    required this.today,
    this.timed = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final stage = eval.stageOn(today);
    final days = eval.daysFrom(today);
    // Plus de note à venir : l'état qui en annonce une serait faux.
    final stopped =
        eval.coursArrete &&
        const {
          EvaluationStage.draft,
          EvaluationStage.upcoming,
          EvaluationStage.today,
          EvaluationStage.toGrade,
        }.contains(stage);
    final soon =
        timed &&
        !stopped &&
        days > 0 &&
        (stage == EvaluationStage.upcoming || stage == EvaluationStage.draft);
    return Wrap(
      spacing: AppSpacing.tight,
      runSpacing: AppSpacing.xs,
      children: [
        if (stopped)
          EteeloTonePill(
            icon: Icons.block_rounded,
            label: l10n.crsEvStoppedShort,
            ink: AppColors.textSecondary,
            soft: AppColors.crsNeutralSoft,
          )
        else
          _stage(l10n, stage),
        // À découvrir tant que l'épreuve n'est pas passée.
        if (eval.direction != null && days >= 0 && !eval.isLocked)
          EteeloTonePill(
            icon: Icons.account_balance_outlined,
            label: l10n.crsDirPill,
            ink: AppColors.bleuArdoise,
            soft: AppColors.bleuArdoiseSoft,
          ),
        if (soon)
          EteeloTonePill(
            icon: Icons.schedule_rounded,
            label: l10n.crsEvInDays(days),
            ink: AppColors.textMutedAa,
            soft: AppColors.crsNeutralSoft,
          ),
      ],
    );
  }

  static Widget _stage(AppLocalizations l10n, EvaluationStage stage) {
    final (icon, label, ink, soft) = switch (stage) {
      EvaluationStage.refused => (
        Icons.error_outline_rounded,
        l10n.crsEvStageRefused,
        AppColors.error,
        AppColors.crsLowSoft,
      ),
      EvaluationStage.draft => (
        Icons.edit_note_rounded,
        l10n.crsEvStageDraft,
        AppColors.textSecondary,
        AppColors.crsNeutralSoft,
      ),
      EvaluationStage.upcoming => (
        Icons.calendar_today_outlined,
        l10n.crsEvStageUpcoming,
        AppColors.textSecondary,
        AppColors.crsNeutralSoft,
      ),
      EvaluationStage.today => (
        Icons.today_rounded,
        l10n.crsEvStageToday,
        AppColors.bleuArdoise,
        AppColors.bleuArdoiseSoft,
      ),
      EvaluationStage.toGrade => (
        Icons.edit_outlined,
        l10n.crsEvStageToGrade,
        AppColors.warningInk,
        AppColors.crsTodoSoft,
      ),
      EvaluationStage.toPublish => (
        Icons.send_outlined,
        l10n.crsEvStageToPublish,
        AppColors.warningInk,
        AppColors.crsTodoSoft,
      ),
      EvaluationStage.published => (
        Icons.check_rounded,
        l10n.crsEvStagePublished,
        AppColors.vertSavane,
        AppColors.crsDoneSoft,
      ),
    };
    return EteeloTonePill(icon: icon, label: label, ink: ink, soft: soft);
  }
}

/// « 2 à faire » ; rien quand tout est fait.
class TodoPill extends StatelessWidget {
  final int count;

  const TodoPill({super.key, required this.count});

  @override
  Widget build(BuildContext context) => count == 0
      ? const SizedBox.shrink()
      : EteeloTonePill(
          icon: Icons.edit_outlined,
          label: AppLocalizations.of(context)!.crsEvTodoCount(count),
          ink: AppColors.warningInk,
          soft: AppColors.crsTodoSoft,
        );
}
