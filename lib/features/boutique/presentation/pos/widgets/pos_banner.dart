import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_overtitle.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_pill.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/presentation/v2/boutique_banner_inset.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc A : le titre, l'aide, le panier et le repère de la vente. Sur une
/// fenêtre basse, il se resserre : ni surtitre, ni aide, ni repère (Q8).
class PosBanner extends StatelessWidget {
  final DateTime today;
  final String? cashierName;
  final Widget cartButton;

  const PosBanner({
    super.key,
    required this.today,
    required this.cashierName,
    required this.cartButton,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final low =
        MediaQuery.sizeOf(context).height <
        AppBreakpoints.bannerCompactMaxHeight;
    return LayoutBuilder(
      builder: (context, box) {
        final phone = box.maxWidth < AppBreakpoints.dataTableCardsMax;
        final beside = low || box.maxWidth >= AppBreakpoints.detailCompactMax;
        final head = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!low) ...[
              KubaBannerOvertitle(l10n.boutiquePosOvertitle),
              const SizedBox(height: AppSpacing.xs),
            ],
            Text(
              l10n.boutiquePosTitle,
              style: AppTypography.serifTitle.copyWith(
                color: AppColors.kubaBannerOn,
                fontSize: phone || low
                    ? AppDimensions.feBannerTitleCompact
                    : AppDimensions.finBillHeroTitle,
              ),
            ),
            if (!low) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.boutiquePosSubtitle,
                style: AppTypography.finance.copyWith(
                  color: AppColors.kubaBannerOnMuted,
                ),
              ),
            ],
          ],
        );
        return Semantics(
          container: true,
          header: true,
          child: KubaBanner(
            stripe: false,
            goldFilet: true,
            child: Padding(
              padding: phone || low
                  ? EdgeInsets.zero
                  : BoutiqueBannerInset.wide,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (beside)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: head),
                        const SizedBox(width: AppSpacing.lg),
                        Flexible(
                          child: Align(
                            heightFactor: 1,
                            alignment: AlignmentDirectional.topEnd,
                            child: cartButton,
                          ),
                        ),
                      ],
                    )
                  else ...[
                    head,
                    const SizedBox(height: AppSpacing.md),
                    cartButton,
                  ],
                  if (!low) ...[
                    const SizedBox(height: AppSpacing.md),
                    KubaBannerPill(icon: Icons.lock_outline, text: _mark(l10n)),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _mark(AppLocalizations l10n) {
    final cashier = cashierName;
    return cashier == null || cashier.isEmpty
        ? l10n.boutiquePosSaleMark(today)
        : l10n.boutiquePosSaleMarkBy(cashier, today);
  }
}
