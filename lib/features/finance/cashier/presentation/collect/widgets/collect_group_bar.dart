import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// La tête d'un groupe de tranches (R5) : « À régler maintenant 120 $ » sur
/// fond d'alerte, ou « Prochaines échéances 160 $ » ; « Tout cocher » /
/// « Tout décocher » à droite.
class CollectGroupBar extends StatelessWidget {
  final bool late;
  final String title;
  final MoneyBag total;
  final String action;
  final VoidCallback onAction;

  const CollectGroupBar({
    super.key,
    required this.late,
    required this.title,
    required this.total,
    required this.action,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final ink = late ? AppColors.error : AppColors.textPrimary;
    final amounts = [
      for (final m in total.entries) MoneyFormat.compact(m),
    ].join(' · ');
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.sm,
        AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: late ? AppColors.finBillAccountLateWash : AppColors.surfaceAlt,
        borderRadius: AppRadius.brMd,
      ),
      child: Row(
        children: [
          Icon(
            late ? Icons.error_outline : Icons.calendar_today_outlined,
            size: AppDimensions.detailMiniIconSize,
            color: ink,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  if (amounts.isNotEmpty) TextSpan(text: '   $amounts'),
                ],
              ),
              style: AppTypography.labelMedium.copyWith(color: ink),
            ),
          ),
          OutlinedButton(
            onPressed: onAction,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, AppDimensions.minTouchTarget),
              foregroundColor: ink,
              backgroundColor: AppColors.surface,
              side: BorderSide(
                color: late
                    ? AppColors.finBillAccountLateBorder
                    : AppColors.border,
              ),
              shape: const StadiumBorder(),
              textStyle: AppTypography.labelMedium,
            ),
            child: Text(action),
          ),
        ],
      ),
    );
  }
}
