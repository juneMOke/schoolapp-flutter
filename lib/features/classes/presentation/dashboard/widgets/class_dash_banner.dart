import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_overtitle.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_figures.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/helpers/class_dash_texts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau : titre et année, puis, quand les chiffres sont là, le résumé,
/// la fraîcheur et les tuiles.
class ClassDashBanner extends StatelessWidget {
  /// `null` tant que l'année en cours n'est pas connue.
  final Widget? year;

  /// `null` pendant le chargement et en erreur : la tête seule.
  final ClassDashFigures? figures;
  final Widget? freshness;
  final Widget? tiles;

  const ClassDashBanner({
    super.key,
    this.year,
    this.figures,
    this.freshness,
    this.tiles,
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
    final narrow = classDashNarrow(context);
    final shown = figures;
    return KubaBanner(
      child: Padding(
        padding: narrow ? EdgeInsets.zero : _wide,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _head(l10n, narrow),
            if (shown != null) ...[
              const SizedBox(height: AppSpacing.lg),
              const Divider(
                height: 1,
                color: AppColors.calendarBannerTileBorder,
              ),
              const SizedBox(height: AppSpacing.gridGap),
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    l10n.clsDashSummary(
                      shown.classCount,
                      shown.cycles.length,
                      shown.average.round(),
                    ),
                    style: AppTypography.finance.copyWith(
                      color: AppColors.kubaBannerOn,
                    ),
                  ),
                  ?freshness,
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              ?tiles,
            ],
          ],
        ),
      ),
    );
  }

  Widget _head(AppLocalizations l10n, bool narrow) {
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KubaBannerOvertitle(l10n.clsDashEyebrow),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          header: true,
          child: Text(
            l10n.clsDashTitle,
            style: AppTypography.serifTitle.copyWith(
              color: AppColors.kubaBannerOn,
              fontSize: narrow
                  ? AppTypography.headlineMedium.fontSize
                  : AppTypography.headlineLarge.fontSize,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimensions.clsDashIntroMax,
          ),
          child: Text(
            l10n.clsDashIntro,
            style: AppTypography.finance.copyWith(
              color: AppColors.kubaBannerOnMuted,
            ),
          ),
        ),
      ],
    );
    final year = this.year;
    if (year == null) return texts;
    if (narrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: [texts, year],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.lg,
      children: [
        Expanded(child: texts),
        year,
      ],
    );
  }
}
