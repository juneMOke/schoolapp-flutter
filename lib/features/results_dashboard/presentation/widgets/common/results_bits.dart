import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'animation est-elle permise ? (reduced-motion respecté partout.)
bool resultsMotion(BuildContext context) =>
    !(MediaQuery.maybeOf(context)?.disableAnimations ?? false);

/// Un nombre qui monte vers sa valeur, et défile vers la suivante quand la
/// page change de question. Sans animation, la valeur est posée d'emblée.
class ResultsCount extends StatelessWidget {
  final double? value;
  final String Function(double value) format;
  final TextStyle style;

  const ResultsCount({
    super.key,
    required this.value,
    required this.format,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    final target = value;
    if (target == null) return Text('—', style: style);
    if (!resultsMotion(context)) return Text(format(target), style: style);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: target),
      duration: AppMotion.entranceSlow,
      curve: AppMotion.outCurve,
      builder: (context, v, _) => Text(format(v), style: style),
    );
  }
}

/// « +2 pts vs P3 » : vert en hausse, rouge en baisse, neutre « stable ».
class ResultsDeltaChip extends StatelessWidget {
  final double delta;
  final String? versus;

  const ResultsDeltaChip({super.key, required this.delta, this.versus});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final points = ResultsFormat.deltaPoints(delta);
    final (Color ink, Color soft, IconData? icon) = switch (points.sign) {
      1 => (AppColors.rtbUpInk, AppColors.rtbClosedSoft, Icons.trending_up),
      -1 => (AppColors.rtbDownInk, AppColors.rtbDownSoft, Icons.trending_down),
      _ => (AppColors.textSecondary, AppColors.surfaceAlt, null),
    };
    final text = ResultsFormat.delta(l10n, delta);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingS,
        vertical: AppDimensions.spacingXS,
      ),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(AppDimensions.rtbChipRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: AppDimensions.rtbStatusIcon, color: ink),
            const SizedBox(width: AppDimensions.spacingXS),
          ],
          Flexible(
            child: Text(
              versus == null ? text : l10n.rtbVersus(text, versus!),
              style: AppTextStyles.caption.copyWith(
                color: ink,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Une pastille de statut : icône et libellé, sur le voile du statut.
class ResultsStatusTag extends StatelessWidget {
  final ResultsStatut statut;
  final bool group;

  const ResultsStatusTag({super.key, required this.statut, this.group = false});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (ink, soft) = ResultsFormat.statutColors(statut);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingS - AppDimensions.spacingXS,
        vertical: AppDimensions.spacingXS,
      ),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(AppDimensions.rtbChipRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            ResultsFormat.statutIcon(statut),
            size: AppDimensions.rtbStatusIcon,
            color: ink,
          ),
          const SizedBox(width: AppDimensions.spacingXS),
          Text(
            group
                ? ResultsFormat.groupStatut(l10n, statut)
                : ResultsFormat.statut(l10n, statut),
            style: AppTextStyles.caption.copyWith(
              color: ink,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Une jauge horizontale qui pousse depuis zéro (`percent` sur 100).
class ResultsGauge extends StatelessWidget {
  final double? percent;
  final Color color;
  final Color track;
  final double height;

  const ResultsGauge({
    super.key,
    required this.percent,
    required this.color,
    this.track = AppColors.rtbGaugeTrack,
    this.height = AppDimensions.rtbGauge,
  });

  @override
  Widget build(BuildContext context) {
    final target = ((percent ?? 0) / 100).clamp(0.0, 1.0);
    Widget bar(double f) => ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            Positioned.fill(child: ColoredBox(color: track)),
            FractionallySizedBox(
              widthFactor: f,
              heightFactor: 1,
              child: ColoredBox(color: color),
            ),
          ],
        ),
      ),
    );
    if (!resultsMotion(context)) return bar(target);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: target),
      duration: AppMotion.entranceSlow,
      curve: AppMotion.outCurve,
      builder: (context, f, _) => bar(f),
    );
  }
}

/// Deux boutons segmentés (« Moyenne / Réussite », « Dans l'ordre / Du
/// meilleur »), cibles ≥ 48 dp.
class ResultsSegmented<T> extends StatelessWidget {
  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;

  const ResultsSegmented({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<T>(
      segments: [
        for (final (v, label) in options)
          ButtonSegment<T>(value: v, label: Text(label)),
      ],
      selected: {value},
      showSelectedIcon: false,
      onSelectionChanged: (s) => onChanged(s.first),
      style: SegmentedButton.styleFrom(
        minimumSize: const Size(0, AppDimensions.minTouchTarget),
        selectedBackgroundColor: AppColors.surfaceRaised,
        selectedForegroundColor: AppColors.bleuProfond,
        backgroundColor: AppColors.surfaceAlt,
        foregroundColor: AppColors.textSecondary,
        textStyle: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}
