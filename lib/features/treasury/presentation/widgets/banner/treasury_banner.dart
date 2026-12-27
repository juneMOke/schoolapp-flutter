import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_overtitle.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_window.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/banner/treasury_sync_pill.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau sombre des trois écrans de la trésorerie. Il reste à l'écran
/// dans tous les états ; sans chiffres (chargement, erreur, aucune caisse), il
/// ne garde que son titre et sa pastille réseau.
class TreasuryBanner extends StatelessWidget {
  final String title;

  /// La situation du jour, ou ce que fait l'écran ; `null` tant qu'on ne sait
  /// pas.
  final String? subtitle;

  /// L'année scolaire, dans le surtitre ; `null` tant qu'on ne la sait pas.
  final String? yearName;
  final bool offline;

  /// L'heure des chiffres affichés.
  final DateTime? readAt;

  /// À droite de la pastille réseau (« Nouvelle caisse »).
  final Widget? action;

  /// Entre le titre et les tuiles (la frise « Ce soir »).
  final Widget? strip;
  final Widget? tiles;
  final Widget? tabs;

  const TreasuryBanner({
    super.key,
    required this.title,
    required this.offline,
    this.subtitle,
    this.yearName,
    this.readAt,
    this.action,
    this.strip,
    this.tiles,
    this.tabs,
  });

  static const _wide = EdgeInsets.fromLTRB(
    AppDimensions.finFeesBannerInset,
    AppDimensions.finFeesBannerTop,
    AppDimensions.finFeesBannerInset,
    AppDimensions.finFeesBannerInsetV,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final narrow = TreasuryWindow.isNarrow(context);
    final texts = Semantics(
      header: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          KubaBannerOvertitle(
            yearName == null
                ? l10n.menuTreasury
                : l10n.treasuryEyebrowYear(yearName!),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            title,
            style: AppTypography.serifTitle.copyWith(
              color: AppColors.kubaBannerOn,
              fontSize: narrow
                  ? AppTypography.headlineMedium.fontSize
                  : AppTypography.headlineLarge.fontSize,
            ),
          ),
          if (subtitle case final text?) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              text,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.kubaBannerOnMuted,
              ),
            ),
          ],
        ],
      ),
    );
    final side = Wrap(
      spacing: AppSpacing.sm + 2,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        TreasurySyncPill(offline: offline, readAt: readAt),
        ?action,
      ],
    );
    return KubaBanner(
      stripe: false,
      goldFilet: true,
      child: Padding(
        padding: narrow ? EdgeInsets.zero : _wide,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (narrow) ...[
              texts,
              const SizedBox(height: AppSpacing.md),
              side,
            ] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: texts),
                  const SizedBox(width: AppSpacing.lg),
                  side,
                ],
              ),
            if (strip case final strip?) ...[
              const SizedBox(height: AppSpacing.lg),
              strip,
            ],
            if (tiles case final tiles?) ...[
              const SizedBox(height: AppSpacing.lg),
              tiles,
            ],
            if (tabs case final tabs?) ...[
              const SizedBox(height: AppSpacing.lg),
              Align(alignment: AlignmentDirectional.centerStart, child: tabs),
            ],
          ],
        ),
      ),
    );
  }
}
