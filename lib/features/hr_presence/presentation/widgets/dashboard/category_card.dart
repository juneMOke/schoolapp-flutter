import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_category_key.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/helpers/hr_personnel_labels.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_overview.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_dash_labels.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/dash_card.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/dash_marks.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Par catégorie » : présence et ponctualité du mois, une paire de barres
/// par catégorie du personnel.
class CategoryCard extends StatelessWidget {
  final HrAttendanceOverview overview;

  const CategoryCard({super.key, required this.overview});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final categories = overview.categories;
    return DashCard(
      icon: Icons.groups_outlined,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.finFeesIconBlueSoft,
      title: l10n.hrPresDashCategory(
        HrPresenceDashLabels.month(
          overview.month,
          MaterialLocalizations.of(context),
        ),
      ),
      subtitle: l10n.hrPresDashCategoryHint,
      child: categories.isEmpty
          ? Text(
              l10n.hrPresDashCategoryNone,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            )
          : Column(
              children: [
                for (final (index, category) in categories.indexed) ...[
                  if (index > 0) const SizedBox(height: AppSpacing.lg),
                  _Category(category: category),
                ],
              ],
            ),
    );
  }
}

class _Category extends StatelessWidget {
  final HrAttendanceCategory category;

  const _Category({required this.category});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final key = HrCategoryKey.of(category.category);
    return MergeSemantics(
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: AppDimensions.hrPresDashLegendDot,
                height: AppDimensions.hrPresDashLegendDot,
                decoration: BoxDecoration(
                  color: HrPersonnelLabels.categoryColor(key),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  HrPersonnelLabels.category(l10n, key),
                  style: AppTypography.finance.copyWith(
                    color: AppColors.financeInk,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                l10n.hrAgentsCount(category.staffCount),
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textMutedAa,
                ),
              ),
            ],
          ),
          _bar(
            context,
            l10n,
            l10n.hrPresDashPresence,
            category.presenceRatePct,
            HrPresenceDashLabels.onTime,
          ),
          _bar(
            context,
            l10n,
            l10n.hrPresDashPunctuality,
            category.punctualityPct,
            HrPresenceDashLabels.late,
          ),
        ],
      ),
    );
  }

  static Widget _bar(
    BuildContext context,
    AppLocalizations l10n,
    String label,
    int? value,
    Color color,
  ) {
    final scaler = MediaQuery.textScalerOf(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Row(
        children: [
          SizedBox(
            width: scaler.scale(AppDimensions.hrPresDashCategoryLabel),
            child: Text(
              label,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.financeInk,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: DashBar(value: value ?? 0, color: color),
          ),
          SizedBox(
            width: scaler.scale(AppDimensions.hrPresDashCategoryValue),
            child: Text(
              HrPresenceDashLabels.percent(value, l10n),
              textAlign: TextAlign.end,
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.financeInk,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
