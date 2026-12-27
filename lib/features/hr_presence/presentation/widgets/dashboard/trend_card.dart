import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/dash_marks.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_overview.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_dash_labels.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/dash_card.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/trend_chart.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Tendance sur {n} semaines » : présence et ponctualité, semaine par
/// semaine, sur l'année scolaire seulement. Sous deux semaines pointées, une
/// phrase : un point ne fait pas une tendance.
class TrendCard extends StatelessWidget {
  final HrAttendanceOverview overview;

  const TrendCard({super.key, required this.overview});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final weeks = overview.trend;
    return DashCard(
      icon: Icons.trending_up_rounded,
      tone: AppColors.presenceMarkPresent,
      toneSoft: AppColors.presenceMarkPresentSoft,
      title: l10n.hrPresDashTrend(overview.hasTrend ? weeks.length : 0),
      subtitle: l10n.hrPresDashTrendHint,
      child: overview.hasTrend
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DashLegend(
                  entries: [
                    (
                      label: l10n.hrPresDashPresence,
                      color: HrPresenceDashLabels.onTime,
                      count: null,
                    ),
                    (
                      label: l10n.hrPresDashPunctuality,
                      color: HrPresenceDashLabels.late,
                      count: null,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                TrendChart(weeks: weeks),
              ],
            )
          : Text(
              l10n.hrPresDashTrendTooFew,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
    );
  }
}
