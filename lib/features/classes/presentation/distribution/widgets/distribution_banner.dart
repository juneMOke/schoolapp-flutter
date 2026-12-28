import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_action.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_overtitle.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau de la page : surtitre, titre, phrase, retour, étiquettes, puis
/// les tuiles.
class DistributionBanner extends StatelessWidget {
  final String overtitle;
  final String title;
  final String phrase;
  final VoidCallback? onBack;
  final List<Widget> pills;

  /// La première tuile est la plus large.
  final List<Widget> tiles;

  const DistributionBanner({
    super.key,
    required this.overtitle,
    required this.title,
    required this.phrase,
    this.onBack,
    this.pills = const [],
    this.tiles = const [],
  });

  static const _wide = EdgeInsets.fromLTRB(
    AppDimensions.finFeesBannerInset,
    AppDimensions.finFeesBannerTop,
    AppDimensions.finFeesBannerInset,
    AppDimensions.finFeesBannerInsetV,
  );

  @override
  Widget build(BuildContext context) {
    final narrow =
        MediaQuery.sizeOf(context).width < AppBreakpoints.detailCompactMax;
    return KubaBanner(
      child: Padding(
        padding: narrow ? EdgeInsets.zero : _wide,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _head(context, narrow),
            if (pills.isNotEmpty || tiles.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              const Divider(
                height: 1,
                color: AppColors.calendarBannerTileBorder,
              ),
            ],
            if (pills.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: pills,
              ),
            ],
            if (tiles.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              _TileRows(tiles),
            ],
          ],
        ),
      ),
    );
  }

  Widget _head(BuildContext context, bool narrow) {
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KubaBannerOvertitle(overtitle),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          header: true,
          child: Text(
            title,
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
            maxWidth: AppDimensions.clsRepIntroMax,
          ),
          child: Text(
            phrase,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.kubaBannerOnMuted,
            ),
          ),
        ),
      ],
    );
    final back = onBack;
    if (back == null) return texts;
    final button = KubaBannerAction(
      label: AppLocalizations.of(context)!.clsRepBack,
      icon: Icons.arrow_back_rounded,
      fill: AppColors.surfaceRaised,
      ink: AppColors.financeInk,
      corners: AppRadius.brMd,
      onPressed: back,
    );
    return narrow
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.md,
            children: [texts, button],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.lg,
            children: [
              Expanded(child: texts),
              button,
            ],
          );
  }
}

/// Une ligne ; en étroit la première seule, puis deux par deux ; entre les
/// deux, trois puis une.
class _TileRows extends StatelessWidget {
  static const _firstFlex = 23;
  static const _flex = 19;

  final List<Widget> tiles;

  const _TileRows(this.tiles);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final narrow =
          MediaQuery.sizeOf(context).width < AppBreakpoints.detailCompactMax;
      final room = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
      final rows = room >= AppBreakpoints.clsRepTilesRowMin
          ? [tiles]
          : narrow
          ? [
              tiles.take(1).toList(),
              for (var i = 1; i < tiles.length; i += 2)
                tiles.skip(i).take(2).toList(),
            ]
          : [
              tiles.take(3).toList(),
              if (tiles.length > 3) tiles.skip(3).toList(),
            ];
      return Column(
        spacing: AppSpacing.tight,
        children: [
          for (final (index, row) in rows.indexed)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.tight,
                children: [
                  for (final (i, tile) in row.indexed)
                    Expanded(
                      flex: index == 0 && i == 0 ? _firstFlex : _flex,
                      child: tile,
                    ),
                  // Une tuile seule en bas garde sa moitié.
                  if (narrow && index > 0 && row.length == 1)
                    const Spacer(flex: _flex),
                ],
              ),
            ),
        ],
      );
    },
  );
}
