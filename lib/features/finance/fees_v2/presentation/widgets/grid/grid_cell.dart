import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_item.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/rules/fee_schedule_rules.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_text.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_type.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une case de la grille : le total du frais pour la classe et son
/// découpage, ou « + » si la classe ne l'a pas (toucher l'y ajoute).
class GridCell extends StatelessWidget {
  final FeeItem item;
  final String levelId;
  final String levelName;
  final bool washed;

  /// Survolée elle-même : elle se soulève (M7).
  final bool hovered;
  final Color wash;
  final ValueChanged<bool> onHover;
  final VoidCallback? onTap;

  const GridCell({
    super.key,
    required this.item,
    required this.levelId,
    required this.levelName,
    required this.washed,
    required this.hovered,
    required this.wash,
    required this.onHover,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final has = item.appliesTo(levelId);
    final installments = item.installmentsOf(levelId);
    final Widget content;
    if (has) {
      final count = installments.length;
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            FinFeesText.money(ClassFee(item, installments).total),
            style: FinFeesType.amount,
          ),
          Text(
            count <= 1 ? l10n.finFeesOnce : l10n.finFeesInstallmentCount(count),
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.textMuted,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      );
    } else {
      content = onTap == null
          ? Text(
              '—',
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textMuted,
              ),
            )
          : Tooltip(
              message: l10n.finFeesGridAdd(item.name, levelName),
              child: const Icon(Icons.add_rounded, color: AppColors.textMuted),
            );
    }
    final lift = hovered && onTap != null;
    final up = lift && !etReduceMotion(context);
    return MouseRegion(
      onEnter: (_) => onHover(true),
      onExit: (_) => onHover(false),
      child: AnimatedContainer(
        duration: etDuration(context, AppMotion.fast),
        color: washed ? wash : wash.withValues(alpha: 0),
        child: Semantics(
          button: onTap != null,
          label: has ? null : l10n.finFeesGridAdd(item.name, levelName),
          child: InkWell(
            onTap: onTap,
            child: AnimatedContainer(
              duration: etDuration(context, AppMotion.fast),
              curve: AppMotion.easeOut,
              transform: Matrix4.translationValues(
                0,
                up ? -AppDimensions.finFeesCellLift : 0,
                0,
              ),
              constraints: const BoxConstraints(
                minHeight: AppDimensions.finFeesGridRowHeight,
              ),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              alignment: AlignmentDirectional.centerEnd,
              decoration: BoxDecoration(
                color: AppColors.surfaceRaised.withValues(alpha: lift ? 1 : 0),
                borderRadius: const BorderRadius.all(
                  Radius.circular(AppDimensions.finFeesCellRadius),
                ),
                boxShadow: [
                  BoxShadow(
                    color: lift
                        ? AppColors.motionLiftShadow
                        : AppColors.motionLiftShadowNone,
                    blurRadius: AppDimensions.finFeesCardShadowBlur,
                    offset: const Offset(0, AppDimensions.finFeesCardShadowY),
                  ),
                ],
              ),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}
