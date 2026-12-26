import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dashboard/todo_point_card.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dashboard.dart';
import 'package:school_app_flutter/features/boutique/presentation/v2/article_size_text.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que chaque point ouvre (I3).
class ShopTodoActions {
  final VoidCallback onOverdue;

  /// `null` : le compte n'ouvre pas Articles et stock.
  final VoidCallback? onOutOfStock;
  final VoidCallback onCancelled;
  final VoidCallback? onGaps;
  final VoidCallback onAnomalies;

  const ShopTodoActions({
    required this.onOverdue,
    required this.onOutOfStock,
    required this.onCancelled,
    required this.onGaps,
    required this.onAnomalies,
  });
}

/// Bloc B (R6) : un point n'apparaît que s'il compte au moins 1. Rien à
/// faire se dit d'une ligne verte (Q6).
class ShopTodoPanel extends StatelessWidget {
  final ShopTodo todo;
  final double width;
  final ShopTodoActions actions;

  const ShopTodoPanel({
    super.key,
    required this.todo,
    required this.width,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final points = _points(l10n);
    return ResultsPanel(
      icon: Icons.check_circle_outline_rounded,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.finDashUsdWash,
      title: l10n.finDashToProcessTitle,
      subtitle: l10n.shopDashTodoSubtitle,
      child: points.isEmpty
          ? Row(
              children: [
                const Icon(
                  Icons.check_rounded,
                  size: AppDimensions.finFeesEditIcon,
                  color: AppColors.vertSavane,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.shopDashTodoNone,
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.vertSavane,
                    ),
                  ),
                ),
              ],
            )
          : LayoutBuilder(
              builder: (context, c) {
                final perRow = width >= AppBreakpoints.detailCompactMax ? 2 : 1;
                final w = (c.maxWidth - (perRow - 1) * AppSpacing.md) / perRow;
                return Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.md,
                  children: [
                    for (final p in points)
                      SizedBox(
                        width: w,
                        child: TodoPointCard(point: p, lively: true),
                      ),
                  ],
                );
              },
            ),
    );
  }

  List<TodoPoint> _points(AppLocalizations l10n) {
    TodoPoint point(
      IconData icon,
      String Function(int, String) title,
      int count,
      String body,
      VoidCallback? onTap, {
      bool red = false,
    }) => TodoPoint(
      icon: icon,
      tone: red ? AppColors.finDashPointRed : AppColors.finDashPointOcre,
      toneSoft: red
          ? AppColors.finDashPointRedSoft
          : AppColors.finDashPointOcreSoft,
      title: title(count, formatCount(count)),
      body: body,
      onTap: onTap,
    );
    return [
      if (todo.overdueDeliveries > 0)
        point(
          Icons.schedule_rounded,
          l10n.shopDashOverdueTitle,
          todo.overdueDeliveries,
          l10n.shopDashOverdueBody,
          actions.onOverdue,
        ),
      if (todo.outOfStockCount > 0)
        point(
          Icons.warning_amber_rounded,
          l10n.shopDashOutTitle,
          todo.outOfStockCount,
          [
            for (final item in todo.outOfStockItems)
              [
                item.label,
                if (item.size case final size?) articleSizeText(l10n, size),
              ].join(' '),
            if (todo.outOfStockCount > todo.outOfStockItems.length) '…',
          ].join(', '),
          actions.onOutOfStock,
          red: true,
        ),
      if (todo.cancelledCount > 0)
        point(
          Icons.block_rounded,
          l10n.shopDashCancelledTitle,
          todo.cancelledCount,
          todo.cancelledReasonCodes.map(l10n.shopSaleReason).toSet().join(', '),
          actions.onCancelled,
          red: true,
        ),
      if (todo.inventoryGaps > 0)
        point(
          Icons.checklist_rounded,
          l10n.shopDashGapsTitle,
          todo.inventoryGaps,
          l10n.shopDashGapsBody,
          actions.onGaps,
        ),
      if (todo.anomalies > 0)
        point(
          Icons.error_outline_rounded,
          l10n.shopDashAnomaliesTitle,
          todo.anomalies,
          l10n.shopDashAnomaliesBody,
          actions.onAnomalies,
          red: true,
        ),
    ];
  }
}
