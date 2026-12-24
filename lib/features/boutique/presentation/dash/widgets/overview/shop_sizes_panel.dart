import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/charts/chart_entrance.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_size.dart';
import 'package:school_app_flutter/features/boutique/presentation/v2/article_size_text.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc F : les tailles demandées, âges en bleu, S à XL en terre cuite. Une
/// lecture, sans clic : elle prépare la commande.
class ShopSizesPanel extends StatelessWidget {
  final List<({String size, int quantity})> sizes;

  const ShopSizesPanel({super.key, required this.sizes});

  static Color _ink(String size) => ArticleSizes.ageOf(size) == null
      ? AppColors.terreCuite
      : AppColors.bleuArdoise;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final top = sizes.fold(0, (m, s) => s.quantity > m ? s.quantity : m);
    final small = AppTypography.labelSmall.copyWith(
      color: AppColors.textMutedAa,
    );
    return ResultsPanel(
      icon: Icons.checkroom_outlined,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.finDashUsdWash,
      title: l10n.shopDashSizes,
      subtitle: l10n.shopDashSizesSub,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ChartEntrance(
            builder: (context, motion) => Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final (i, s) in sizes.indexed)
                  Expanded(
                    child: Tooltip(
                      message: l10n.shopDashSizeCount(
                        articleSizeText(l10n, s.size),
                        s.quantity,
                        formatCount(s.quantity),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs / 2,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _bar(s, top, motion, i),
                            const SizedBox(height: AppSpacing.tight),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                articleSizeShort(s.size),
                                style: small,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xs,
            children: [
              _legend(AppColors.bleuArdoise, l10n.shopDashSizesAges, small),
              _legend(AppColors.terreCuite, l10n.shopDashSizesLetters, small),
            ],
          ),
        ],
      ),
    );
  }

  /// Une taille jamais vendue garde un trait : son absence se lit.
  Widget _bar(
    ({String size, int quantity}) s,
    int top,
    ChartMotion motion,
    int i,
  ) {
    final full = top == 0
        ? 0.0
        : AppDimensions.shopDashSizeBars * s.quantity / top;
    return Container(
      height: motion
          .lerpValueAt(i, full)
          .clamp(AppDimensions.shopDashSizeBarMin, double.infinity),
      decoration: BoxDecoration(
        color: s.quantity == 0 ? AppColors.border : _ink(s.size),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppDimensions.shopDashSizeBarRadius),
        ),
      ),
    );
  }

  Widget _legend(Color color, String label, TextStyle style) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: AppDimensions.finDashPillDot,
        height: AppDimensions.finDashPillDot,
        decoration: BoxDecoration(color: color, borderRadius: AppRadius.brSm),
      ),
      const SizedBox(width: AppSpacing.tight),
      Flexible(child: Text(label, style: style)),
    ],
  );
}
