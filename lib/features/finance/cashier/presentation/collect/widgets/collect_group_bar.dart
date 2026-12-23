import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/helpers/collect_look.dart';

/// La tête d'un groupe de tranches (R5) : « À régler maintenant 120 $ » sur
/// fond d'alerte, ou « Prochaines échéances 160 $ » en gris-bleu ; « Tout
/// cocher » / « Tout décocher » à droite, dessous au téléphone ([narrow]).
class CollectGroupBar extends StatelessWidget {
  final bool late;
  final bool narrow;
  final String title;
  final MoneyBag total;
  final String action;
  final VoidCallback onAction;

  const CollectGroupBar({
    super.key,
    required this.late,
    this.narrow = false,
    required this.title,
    required this.total,
    required this.action,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final ink = late
        ? AppColors.finCollectLateInk
        : AppColors.finCollectNextInk;
    final amounts = CollectLook.sum(total.entries);
    final head = Row(
      children: [
        Icon(
          late ? Icons.error_outline : Icons.calendar_today_outlined,
          size: AppSpacing.lg,
          color: ink,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: title,
                  style: CollectLook.text(ink, weight: FontWeight.w700),
                ),
                if (amounts.isNotEmpty) TextSpan(text: '   $amounts'),
              ],
            ),
            style: AppTypography.labelMedium.copyWith(
              color: late ? ink : AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical:
            CollectLook.target(context, AppDimensions.finCollectPill) >
                AppDimensions.finCollectPill
            ? 0
            : AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: late
            ? AppColors.finCollectLateWash
            : AppColors.finCollectNextWash,
        borderRadius: AppRadius.brMd,
      ),
      child: narrow
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: head,
                ),
                _button(context),
              ],
            )
          : Row(
              children: [
                Expanded(child: head),
                _button(context),
              ],
            ),
    );
  }

  Widget _button(BuildContext context) => OutlinedButton(
    onPressed: onAction,
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(0, AppDimensions.finCollectPill),
      visualDensity: VisualDensity.standard,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + AppSpacing.xs / 2,
      ),
      foregroundColor: late
          ? AppColors.finCollectLateInk
          : AppColors.bleuArdoise,
      side: BorderSide(
        color: late
            ? AppColors.finBillAccountLateBorder
            : AppColors.finCollectFieldBorder,
      ),
      shape: const StadiumBorder(),
      textStyle: AppTypography.labelSmall.copyWith(fontWeight: FontWeight.w600),
    ),
    child: Text(action),
  );
}
