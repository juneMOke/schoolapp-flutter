import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salaries_view.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_order.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_order_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'onglet « Ordres de paiement » : une carte par Livre de paie.
class SalaryOrdersTab extends StatelessWidget {
  final SalariesView view;
  final bool canPay;
  final ValueChanged<SalaryOrder> onOpen;

  const SalaryOrdersTab({
    super.key,
    required this.view,
    required this.canPay,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      LayoutBuilder(
        builder: (context, box) {
          const gap = AppSpacing.md;
          final columns =
              ((box.maxWidth + gap) / (AppDimensions.depOrderCardMin + gap))
                  .floor()
                  .clamp(1, 3);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < view.orders.length; i += columns) ...[
                if (i > 0) const SizedBox(height: gap),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var j = i; j < i + columns; j++) ...[
                        if (j > i) const SizedBox(width: gap),
                        Expanded(
                          child: j >= view.orders.length
                              ? const SizedBox.shrink()
                              : EtRiseIn(
                                  key: ValueKey(view.orders[j].month),
                                  delay: AppMotion.groupStagger * j,
                                  duration: AppMotion.emphasis,
                                  child: SalaryOrderCard(
                                    order: view.orders[j],
                                    canPay: canPay,
                                    onOpen: () => onOpen(view.orders[j]),
                                  ),
                                ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
      const SizedBox(height: AppSpacing.md),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline,
            size: AppDimensions.detailMiniIconSize,
            color: AppColors.textMutedAa,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              AppLocalizations.of(context)!.depSalFooter,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textMutedAa,
              ),
            ),
          ),
        ],
      ),
    ],
  );
}
