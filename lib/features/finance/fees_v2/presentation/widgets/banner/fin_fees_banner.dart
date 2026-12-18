import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_overtitle.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_tabs.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fin_fees_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau de l'écran : surtitre, titre, sous-titre, onglets « Par
/// classe » / « Grille de l'école », puis ce que la vue y pose — [controls]
/// (sélecteurs ou texte d'aide), [actions] et, par classe, [markers].
class FinFeesBanner extends StatelessWidget {
  final String yearName;
  final FinFeesView view;
  final ValueChanged<FinFeesView> onView;
  final Widget controls;
  final Widget actions;
  final Widget? markers;

  const FinFeesBanner({
    super.key,
    required this.yearName,
    required this.view,
    required this.onView,
    required this.controls,
    required this.actions,
    this.markers,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, c) {
        final phone = c.maxWidth < AppBreakpoints.dataTableCardsMax;
        final wide = c.maxWidth >= AppBreakpoints.detailCompactMax;
        final markers = this.markers;
        return Semantics(
          container: true,
          child: KubaBanner(
            stripe: false,
            goldFilet: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                KubaBannerOvertitle(l10n.finFeesOvertitle(yearName)),
                const SizedBox(height: AppSpacing.tight),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.finFeesTitle,
                    style: AppTypography.displayMedium.copyWith(
                      color: AppColors.kubaBannerOn,
                      fontSize: phone
                          ? AppDimensions.finFeesBannerTitleCompact
                          : AppDimensions.finFeesBannerTitle,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.finFeesSubtitle,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.kubaBannerOnMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: KubaBannerTabs<FinFeesView>(
                    expand: phone,
                    semanticsLabel: l10n.finFeesViewsA11y,
                    selected: view,
                    onSelected: onView,
                    tabs: [
                      KubaBannerTab(
                        value: FinFeesView.byClass,
                        label: l10n.finFeesViewByClass,
                        icon: Icons.school_outlined,
                      ),
                      KubaBannerTab(
                        value: FinFeesView.grid,
                        label: l10n.finFeesViewGrid,
                        icon: Icons.grid_view_rounded,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: controls,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.lg),
                      actions,
                    ],
                  )
                else ...[
                  controls,
                  const SizedBox(height: AppSpacing.lg),
                  actions,
                ],
                if (markers != null) ...[
                  const SizedBox(height: AppSpacing.lg),
                  markers,
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
