import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_layout.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Le bandeau du module : sur-titre, titre, sous-titre, action, puis ce que
/// chaque écran y pose.
class ExpenseHeroFrame extends StatelessWidget {
  final String overtitle;
  final String title;
  final String? subtitle;
  final Widget? action;
  final List<Widget> children;

  /// L'air sous le dernier bloc, en plus de la marge du bandeau.
  final double foot;

  const ExpenseHeroFrame({
    super.key,
    required this.overtitle,
    required this.title,
    this.subtitle,
    required this.children,
    this.action,
    this.foot = AppSpacing.xs,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final wide = !ExpenseLayout.isNarrow(context);
      final beside = box.maxWidth >= AppDimensions.depHeroBeside;
      final action = this.action;
      final head = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            overtitle.toUpperCase(),
            style: AppTypography.depHeroOver.copyWith(color: AppColors.orDoux),
          ),
          const SizedBox(height: AppSpacing.tight),
          Text(
            title,
            style: AppTypography.depHeroTitle.copyWith(
              color: AppColors.kubaBannerOn,
              fontSize: wide ? null : AppDimensions.feBannerTitleCompact,
            ),
          ),
          if (subtitle case final subtitle?) ...[
            const SizedBox(height: AppSpacing.tight),
            ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppDimensions.depHeroTextMax,
              ),
              child: Text(
                subtitle,
                style: AppTypography.depHeroText.copyWith(
                  color: AppColors.kubaBannerOnMuted,
                ),
              ),
            ),
          ],
        ],
      );
      return DecoratedBox(
        decoration: const BoxDecoration(
          borderRadius: AppRadius.brCard,
          boxShadow: AppElevation.shadowRaised,
        ),
        child: KubaBanner(
          stripe: false,
          goldFilet: true,
          side: wide ? AppDimensions.rdSide : AppSpacing.lg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: wide ? AppDimensions.depHeroTop : AppSpacing.xs),
              if (beside)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: head),
                    if (action != null) ...[
                      const SizedBox(width: AppSpacing.lg),
                      action,
                    ],
                  ],
                )
              else ...[
                head,
                if (action != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: action,
                  ),
                ],
              ],
              ...children,
              SizedBox(height: foot),
            ],
          ),
        ),
      );
    },
  );
}

/// Quatre tuiles : sur un rang, ou deux par deux.
class ExpenseTileGrid extends StatelessWidget {
  final List<Widget> tiles;

  /// L'une sous l'autre sur un écran étroit, au lieu de deux par deux.
  final bool stacks;

  const ExpenseTileGrid({super.key, required this.tiles, this.stacks = false});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final perRow = box.maxWidth >= AppBreakpoints.sideBySideMin
          ? 4
          : stacks && ExpenseLayout.isNarrow(context)
          ? 1
          : 2;
      final gap = ExpenseLayout.isNarrow(context)
          ? AppSpacing.sm
          : AppSpacing.md;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < tiles.length; i += perRow) ...[
            if (i > 0) SizedBox(height: gap),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var j = i; j < i + perRow; j++) ...[
                    if (j > i) SizedBox(width: gap),
                    Expanded(child: tiles[j]),
                  ],
                ],
              ),
            ),
          ],
        ],
      );
    },
  );
}
