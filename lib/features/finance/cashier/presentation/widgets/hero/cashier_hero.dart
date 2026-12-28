import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_overtitle.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/widgets/hero/cashier_today_tile.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc A : « Finances · encaissement · 2026-2027 », « Encaisser un parent »,
/// l'aide, « Encaissé aujourd'hui » (à droite du titre, sous l'aide au
/// téléphone), puis les champs de recherche ([fields]).
class CashierHero extends StatelessWidget {
  final String? yearName;
  final int receiptsToday;
  final MoneyBag collectedToday;
  final Widget fields;

  const CashierHero({
    super.key,
    required this.yearName,
    required this.receiptsToday,
    required this.collectedToday,
    required this.fields,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, box) {
        final phone = box.maxWidth < AppBreakpoints.dataTableCardsMax;
        final wide = box.maxWidth >= AppBreakpoints.detailCompactMax;
        final today = CashierTodayTile(
          receipts: receiptsToday,
          amounts: collectedToday,
        );
        final head = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            KubaBannerOvertitle(
              l10n.finBillOvertitle((yearName ?? '').replaceAll('-', '–')),
            ),
            Text(
              l10n.finBillTitle,
              style: AppTypography.serifTitle.copyWith(
                color: AppColors.kubaBannerOn,
                fontSize: wide
                    ? AppDimensions.finBillHeroTitle
                    : AppDimensions.feBannerTitleCompact,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.finBillSubtitle,
              style: AppTypography.finance.copyWith(
                color: AppColors.kubaBannerOnMuted,
              ),
            ),
          ],
        );
        return Semantics(
          container: true,
          header: true,
          child: KubaBanner(
            stripe: false,
            goldFilet: true,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: wide ? AppDimensions.finBillHeroInset : 0,
                vertical: wide ? AppSpacing.sm : 0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!phone)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: head),
                        const SizedBox(width: AppSpacing.lg),
                        today,
                      ],
                    )
                  else ...[
                    head,
                    const SizedBox(height: AppSpacing.md),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: today,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  fields,
                  // La maquette laisse respirer le bandeau sous les champs.
                  SizedBox(height: wide ? AppSpacing.md : AppSpacing.lg),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
