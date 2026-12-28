import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group_bundle.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/helpers/cashier_cycle_tone.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_item.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_schedule_data.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fin_fees_state.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/fin_fees_button.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/grid/grid_calendar.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/grid/grid_cycle_table.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le panneau d'un cycle dans la grille : point de couleur, nom, « n classes
/// · n frais », « Frais pour ce cycle », le tableau, puis le calendrier.
class GridCyclePanel extends StatelessWidget {
  final FeeScheduleData data;

  /// La case que l'on vient d'enregistrer (M6).
  final FinFeesHighlight? highlight;
  final SchoolLevelGroupBundle cycle;
  final bool online;
  final ValueChanged<String> onLevel;
  final VoidCallback? onCreateForCycle;
  final void Function(FeeItem item, String levelId)? onCell;

  const GridCyclePanel({
    super.key,
    required this.data,
    this.highlight,
    required this.cycle,
    required this.online,
    required this.onLevel,
    required this.onCreateForCycle,
    required this.onCell,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tone = financeCycleTone(
      name: cycle.group.name,
      code: cycle.group.code,
    );
    final items = [
      for (final i in data.items)
        if (cycle.levels.any((l) => i.appliesTo(l.id))) i,
    ];
    final create = onCreateForCycle;
    final onCell = this.onCell;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: ResultsPanel.decoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  tone.withValues(alpha: AppDimensions.finFeesCycleHeadTint),
                  tone.withValues(alpha: 0),
                ],
                stops: const [0, AppDimensions.finFeesCycleHeadStop],
              ),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.sm,
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      width: AppDimensions.finFeesCycleDot,
                      height: AppDimensions.finFeesCycleDot,
                      decoration: BoxDecoration(
                        color: tone,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Text(
                      cycle.group.name,
                      style: AppTypography.titleLarge.copyWith(
                        fontFamily: 'Lora',
                        color: AppColors.bleuProfond,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      l10n.finFeesGridCycleMeta(
                        cycle.levels.length,
                        items.length,
                      ),
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
                if (create != null)
                  FinFeesButton(
                    label: l10n.finFeesGridForCycle,
                    icon: Icons.add_rounded,
                    tooltip: online ? null : l10n.finFeesNeedsNetwork,
                    onPressed: online ? create : null,
                  ),
              ],
            ),
          ),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: Text(
                l10n.finFeesGridEmpty,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            )
          else ...[
            ColoredBox(
              color: AppColors.surfaceRaised,
              child: GridCycleTable(
                data: data,
                highlight: highlight,
                cycle: cycle,
                items: items,
                tone: tone,
                onLevel: onLevel,
                onCell: online ? onCell : null,
              ),
            ),
            const Divider(height: 1, color: AppColors.border),
            ColoredBox(
              color: AppColors.finCollectFieldTint,
              child: GridCalendar(data: data, cycle: cycle, items: items),
            ),
          ],
        ],
      ),
    );
  }
}
