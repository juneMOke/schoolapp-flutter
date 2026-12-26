import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_overtitle.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Le bandeau du module : sur-titre, titre, sous-titre, action, puis ce que
/// chaque écran y pose.
class ExpenseHeroFrame extends StatelessWidget {
  final String overtitle;
  final String title;
  final String subtitle;
  final Widget? action;
  final List<Widget> children;

  const ExpenseHeroFrame({
    super.key,
    required this.overtitle,
    required this.title,
    required this.subtitle,
    required this.children,
    this.action,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final wide = box.maxWidth >= AppBreakpoints.detailCompactMax;
      final action = this.action;
      final head = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          KubaBannerOvertitle(overtitle),
          const SizedBox(height: AppSpacing.xs),
          Text(
            title,
            style: AppTypography.serifTitle.copyWith(
              color: AppColors.kubaBannerOn,
              fontSize: wide
                  ? AppDimensions.finBillHeroTitle
                  : AppDimensions.feBannerTitleCompact,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            subtitle,
            style: AppTypography.finance.copyWith(
              color: AppColors.kubaBannerOnMuted,
            ),
          ),
        ],
      );
      return KubaBanner(
        stripe: false,
        goldFilet: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (wide)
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
          ],
        ),
      );
    },
  );
}

/// Quatre tuiles : sur un rang, ou deux par deux.
class ExpenseTileGrid extends StatelessWidget {
  final List<Widget> tiles;

  /// L'une sous l'autre sur un téléphone, au lieu de deux par deux.
  final bool stacks;

  const ExpenseTileGrid({super.key, required this.tiles, this.stacks = false});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final perRow = box.maxWidth >= AppBreakpoints.sideBySideMin
          ? 4
          : stacks && box.maxWidth < AppBreakpoints.phoneNarrowMax
          ? 1
          : 2;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < tiles.length; i += perRow) ...[
            if (i > 0) const SizedBox(height: AppSpacing.sm),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var j = i; j < i + perRow; j++) ...[
                    if (j > i) const SizedBox(width: AppSpacing.sm),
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
