import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_day.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_tones.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_window.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau de la journée (B2) : « Journée en cours · 1 caisse sur 2
/// clôturée », sa jauge ; « Journée clôturée », ou « Journée non clôturée »
/// pour un jour passé qu'on n'a pas clôturé (R10).
///
/// La clôture se lance depuis la carte ou la frise « Ce soir » : un troisième
/// bouton ici serait de trop.
class DayStatusBanner extends StatelessWidget {
  final TreasuryDay day;

  const DayStatusBanner({super.key, required this.day});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final total = day.registers.length;
    final closed = day.closedCount;
    final done = total > 0 && closed == total;
    final tone = done ? TreasuryTones.inflow : TreasuryTones.pending;
    final (title, hint) = done
        ? (l10n.treasuryDayClosedTitle, l10n.treasuryDayReportAvailable)
        : day.isToday
        ? (l10n.treasuryDayOpenTitle, l10n.treasuryDayReportPending)
        : (l10n.treasuryDayMissedTitle, l10n.treasuryDayMissedHint);
    final mark = Container(
      width: AppDimensions.treasuryReportPictogram,
      height: AppDimensions.treasuryReportPictogram,
      decoration: BoxDecoration(
        color: tone.ink,
        borderRadius: BorderRadius.circular(
          AppDimensions.treasuryFormatButtonRadius,
        ),
      ),
      child: Icon(
        done
            ? Icons.lock_outline
            : day.isToday
            ? Icons.schedule
            : Icons.warning_amber_rounded,
        size: AppSpacing.lg + 2,
        color: AppColors.surfaceRaised,
      ),
    );
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: AppTypography.titleSmall.copyWith(color: tone.ink)),
        const SizedBox(height: AppSpacing.xs / 2),
        Text(
          '${l10n.treasuryClosedCount(closed, total)} · $hint',
          style: AppTypography.bodySmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        _Gauge(part: total == 0 ? 0 : closed / total, ink: tone.ink),
      ],
    );
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: tone.soft,
        borderRadius: BorderRadius.circular(
          AppDimensions.treasuryRemainingRadius,
        ),
        border: Border.all(color: tone.border),
      ),
      child: TreasuryWindow.isNarrow(context)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                mark,
                const SizedBox(height: AppSpacing.md),
                words,
              ],
            )
          : Row(
              children: [
                mark,
                const SizedBox(width: AppSpacing.md),
                Expanded(child: words),
              ],
            ),
    );
  }
}

/// La part des caisses clôturées, qui avance à chaque clôture.
class _Gauge extends StatelessWidget {
  final double part;
  final Color ink;

  const _Gauge({required this.part, required this.ink});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(
      maxWidth: AppDimensions.treasuryGaugeMaxWidth,
    ),
    child: TweenAnimationBuilder<double>(
      tween: Tween(end: part),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppMotion.dashBars,
      curve: AppMotion.glide,
      builder: (context, value, _) => LinearProgressIndicator(
        value: value,
        minHeight: AppDimensions.treasuryGaugeHeight,
        color: ink,
        backgroundColor: AppColors.surfaceRaised,
        borderRadius: AppRadius.brPill,
      ),
    ),
  );
}
