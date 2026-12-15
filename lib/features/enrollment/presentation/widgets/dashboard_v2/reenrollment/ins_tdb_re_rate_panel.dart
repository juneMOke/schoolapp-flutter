import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/results/results_ring.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/formatters/long_date_format.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/reenrollment_overview.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/reenrollment/ins_tdb_re_look.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

const int _toneSoftPercent = 12;

/// Le taux de réinscription : l'anneau, puis « J – n » (ou « Aujourd’hui »,
/// « Passage effectué ») et ce qui se passera à l'échéance (§5).
class InsTdbReRatePanel extends StatelessWidget {
  final ReenrollmentOverview overview;
  final String currentYearName;

  const InsTdbReRatePanel({
    super.key,
    required this.overview,
    required this.currentYearName,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final o = overview;
    final color = insTdbReRateColor(o.ratePercent);
    const tone = AppColors.vertSavane;
    final deadline = DateTime.tryParse(o.deadline ?? '');
    final days = o.daysToDeadline;
    final String? head = deadline == null
        ? null
        : o.deadlinePassed
        ? l10n.insTdbRePassed
        : days == 0
        ? l10n.insTdbReToday
        : days == null
        ? null
        : l10n.insTdbReCountdown(days);
    final text = deadline == null
        ? l10n.insTdbReNoDeadline
        : o.deadlinePassed
        ? l10n.insTdbRePassedText(formatLongDay(deadline, l10n))
        : l10n.insTdbReCountdownText(formatLongDay(deadline, l10n));
    final ring = Semantics(
      label: l10n.insTdbReRateA11y(o.ratePercent),
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: AppDimensions.insTdbReRing,
        child: Stack(
          alignment: Alignment.center,
          children: [
            ResultsRing(
              fraction: o.ratePercent / 100,
              size: AppDimensions.insTdbReRing,
              stroke: AppDimensions.insTdbReRingStroke,
              color: color,
              completeColor: color,
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: ResultsCount(
                value: o.ratePercent.toDouble(),
                format: (v) => l10n.insTdbPercent(formatCount(v)),
                style: AppTextStyles.bodyStrong.copyWith(
                  fontSize: AppDimensions.insTdbReRingLabel,
                  color: color,
                  fontFeatures: AppTextStyles.tabularFigures,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (head != null)
          Text(
            head,
            style: AppTypography.calendarCardYear.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          text,
          style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
    return ResultsPanel(
      icon: Icons.sync_rounded,
      tone: tone,
      toneSoft: DashboardTones.teinte(tone, _toneSoftPercent),
      title: l10n.insTdbReRateTitle,
      subtitle: l10n.insTdbReRateSubtitle(
        o.previousAcademicYearName,
        currentYearName,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ring,
          const SizedBox(width: AppSpacing.lg),
          Expanded(child: words),
        ],
      ),
    );
  }
}
