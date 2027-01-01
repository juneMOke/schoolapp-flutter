import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// La ligne qui déplie : toute sa largeur, et la flèche qui se retourne.
class ResultsFillToggle extends StatelessWidget {
  final bool open;
  final VoidCallback onTap;
  final Widget child;

  const ResultsFillToggle({
    super.key,
    required this.open,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    expanded: open,
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.rdTilePad,
              vertical: AppSpacing.sm + 1,
            ),
            child: Row(
              children: [
                Expanded(child: child),
                const SizedBox(width: AppSpacing.md),
                AnimatedRotation(
                  turns: open ? 0.5 : 0,
                  duration: resultsMotion(context)
                      ? AppMotion.chevronTurn
                      : Duration.zero,
                  child: const Icon(
                    Icons.expand_more_rounded,
                    size: AppSpacing.xl,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class ResultsFillChip extends StatelessWidget {
  final String text;
  final Color fill;
  final Color line;
  final Color ink;
  final Widget? avatar;

  const ResultsFillChip({
    super.key,
    required this.text,
    required this.fill,
    required this.line,
    required this.ink,
    this.avatar,
  });

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: fill,
      borderRadius: AppRadius.brPill,
      border: Border.all(color: line),
    ),
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        avatar == null ? AppSpacing.sm + 2 : AppSpacing.xs - 1,
        AppSpacing.xs - 1,
        AppSpacing.sm + 2,
        AppSpacing.xs - 1,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (avatar != null) ...[
            avatar!,
            const SizedBox(width: AppSpacing.tight),
          ],
          Flexible(
            child: Text(
              text,
              style: AppTypography.bodySmall.copyWith(
                color: ink,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
