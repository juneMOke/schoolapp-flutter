import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_action.dart';
import 'package:school_app_flutter/core/components/motion/et_feedback.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/widgets/content_max_width.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/price_grid_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La barre sombre collée en bas pendant la saisie des prix (M9) : le nombre
/// de prix modifiés, annoncé et rebondissant à chaque changement (Q14).
class PriceEditBar extends StatelessWidget {
  final PriceGridState grid;
  final bool online;
  final VoidCallback onQuit;
  final VoidCallback onReview;

  const PriceEditBar({
    super.key,
    required this.grid,
    required this.online,
    required this.onQuit,
    required this.onReview,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final count = grid.changes.length;
    final text = grid.hasInvalid
        ? l10n.boutiqueStockInvalidPrices
        : l10n.boutiqueStockChanges(count);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.xs,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        child: ContentMaxWidth(
          maxWidth: PageContentWidth.wide.maxWidthIn(context),
          heightFactor: 1,
          child: EtRiseIn(
            duration: AppMotion.layout,
            offset: const Offset(0, AppSpacing.lg),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              decoration: const BoxDecoration(
                color: AppColors.bleuProfond,
                borderRadius: AppRadius.brLg,
                boxShadow: AppElevation.shadowPop,
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.xs,
                children: [
                  Semantics(
                    liveRegion: true,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.edit_outlined,
                          size: AppDimensions.finFeesEditIcon,
                          color: AppColors.orDoux,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Flexible(
                          child: EtBump(
                            trigger: count,
                            child: Text(
                              text,
                              style: AppTypography.finance.copyWith(
                                color: AppColors.kubaBannerOn,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      KubaBannerAction(
                        label: l10n.boutiqueStockQuit,
                        height: AppDimensions.boutiqueStockBarButton,
                        onPressed: onQuit,
                      ),
                      KubaBannerAction(
                        label: l10n.boutiqueStockReview,
                        icon: Icons.check_rounded,
                        primary: true,
                        height: AppDimensions.boutiqueStockBarButton,
                        tooltip: online ? null : l10n.boutiqueStockNeedsNetwork,
                        onPressed: online && count > 0 && !grid.hasInvalid
                            ? onReview
                            : null,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
