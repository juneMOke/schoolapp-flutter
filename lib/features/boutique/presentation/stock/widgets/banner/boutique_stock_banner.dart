import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_overtitle.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau : titre, actions (à droite dès que la page est large), tuiles
/// et onglets. Sur une fenêtre basse, il se resserre : le sous-titre cède sa
/// place à la liste (Q8).
class BoutiqueStockBanner extends StatelessWidget {
  static const _actionsShare = 0.62;

  final double pageWidth;
  final Widget? actions;
  final Widget? tiles;
  final Widget? tabs;

  const BoutiqueStockBanner({
    super.key,
    required this.pageWidth,
    this.actions,
    this.tiles,
    this.tabs,
  });

  @override
  Widget build(BuildContext context) {
    final low =
        MediaQuery.sizeOf(context).height <
        AppBreakpoints.bannerCompactMaxHeight;
    final phone = pageWidth < AppBreakpoints.dataTableCardsMax;
    final wide = pageWidth >= AppBreakpoints.sideBySideMin;
    final gap = SizedBox(height: low ? AppSpacing.md : AppSpacing.lg);
    final actions = this.actions;
    final heading = _heading(context, low: low, phone: phone);
    return Semantics(
      container: true,
      child: KubaBanner(
        stripe: false,
        goldFilet: true,
        child: Padding(
          padding: phone
              ? EdgeInsets.zero
              : const EdgeInsets.fromLTRB(
                  AppDimensions.finFeesBannerInset,
                  AppDimensions.finFeesBannerTop,
                  AppDimensions.finFeesBannerInset,
                  AppDimensions.finFeesBannerInsetV,
                ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (wide && actions != null)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: heading),
                    const SizedBox(width: AppSpacing.lg),
                    // En texte agrandi, les gestes passent sur deux rangées
                    // plutôt que d'écraser le titre.
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: pageWidth * _actionsShare,
                      ),
                      child: actions,
                    ),
                  ],
                )
              else ...[
                heading,
                if (actions != null) ...[gap, actions],
              ],
              if (tiles case final t?) ...[gap, t],
              if (tabs case final t?) ...[
                gap,
                Align(alignment: AlignmentDirectional.centerStart, child: t),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _heading(
    BuildContext context, {
    required bool low,
    required bool phone,
  }) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KubaBannerOvertitle(l10n.boutiqueStockOvertitle),
        const SizedBox(height: AppDimensions.finFeesPillPadV),
        Semantics(
          header: true,
          child: Text(
            l10n.boutiqueStockTitle,
            style: AppTypography.serifTitle.copyWith(
              color: AppColors.kubaBannerOn,
              fontSize: phone || low
                  ? AppDimensions.finFeesBannerTitleCompact
                  : AppDimensions.finFeesBannerTitle,
            ),
          ),
        ),
        if (!low) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.boutiqueStockSubtitle,
            style: AppTypography.finance.copyWith(
              color: AppColors.kubaBannerOnMuted,
            ),
          ),
        ],
      ],
    );
  }
}
