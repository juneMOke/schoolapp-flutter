import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/segmented_tab_filter.dart';
import 'package:school_app_flutter/core/components/dashboard/dashboard_range_fields.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/entities/dashboard_window.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_window.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La période (R2) sur le bandeau sombre : cinq onglets qui s'enroulent sur
/// un téléphone, les deux dates de « Période » sur une carte claire, puis la
/// fenêtre comptée et sa comparaison.
class FinDashPeriodBar extends StatelessWidget {
  final FinDashWindow window;
  final ValueChanged<FinDashWindow> onWindow;

  /// « depuis l'ouverture de la caisse, le 3 août 2026 · comparé à … ».
  final String? caption;
  final DateTime? yearStart;

  const FinDashPeriodBar({
    super.key,
    required this.window,
    required this.onWindow,
    this.caption,
    this.yearStart,
  });

  static const _style = SegmentedTabFilterStyle(
    backgroundColor: AppColors.enrollmentBannerTabTray,
    borderColor: AppColors.calendarBannerTileBorder,
    borderRadius: AppDimensions.enrollmentDashboardTabsRadius,
    containerPadding: EdgeInsets.all(AppSpacing.xs),
    containerHeight: null,
    itemHeight: AppDimensions.enrollmentDashboardTabMinHeight,
    itemBorderRadius: AppDimensions.enrollmentDashboardTabRadius,
    selectedBackgroundColor: AppColors.blancCasse,
    selectedForegroundColor: AppColors.bleuProfond,
    unselectedForegroundColor: AppColors.kubaBannerOn,
    selectedShadow: [],
    minimumTapTarget: AppDimensions.minTouchTarget,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tabs = SegmentedTabFilter<FinDashPeriod>(
      semanticsLabel: l10n.finDashPeriodA11y,
      wrap: true,
      style: _style,
      selected: window.period,
      onSelected: (p) {
        if (p == window.period) return;
        if (p == FinDashPeriod.custom) {
          // « Période » s'ouvre sur les trente derniers jours, bornés à la
          // rentrée : l'utilisateur ajuste ensuite.
          final today = SchoolTime.today(DateTime.now());
          final from = today.subtract(const Duration(days: 29));
          final start = yearStart;
          onWindow(
            FinDashWindow.custom(
              start != null && from.isBefore(start) ? start : from,
              today,
            ),
          );
        } else {
          onWindow(FinDashWindow.of(p));
        }
      },
      options: [
        SegmentedTabOption(
          value: FinDashPeriod.today,
          label: l10n.finDashPeriodToday,
        ),
        SegmentedTabOption(
          value: FinDashPeriod.week,
          label: l10n.finDashPeriodWeek,
        ),
        SegmentedTabOption(
          value: FinDashPeriod.month,
          label: l10n.finDashPeriodMonth,
        ),
        SegmentedTabOption(
          value: FinDashPeriod.schoolYear,
          label: l10n.finDashPeriodSchoolYear,
        ),
        SegmentedTabOption(
          value: FinDashPeriod.custom,
          label: l10n.finDashPeriodCustom,
        ),
      ],
    );

    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        tabs,
        if (window.isCustom)
          DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.blancCasse,
              borderRadius: AppRadius.brMd,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: DashboardRangeFields(
                window: DashboardWindow(from: window.from!, to: window.to!),
                yearStart: yearStart,
                onChanged: (w) => onWindow(FinDashWindow.custom(w.from, w.to)),
              ),
            ),
          ),
        if (caption case final text?)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: AppDimensions.detailMiniIconSize,
                color: AppColors.orDoux,
              ),
              const SizedBox(width: AppSpacing.tight),
              Flexible(
                child: Text(
                  text,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.kubaBannerOnMuted,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
