import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_overtitle.dart';
import 'package:school_app_flutter/core/components/dashboard/banner_tile.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un chiffre du bandeau : un montant par devise (jamais additionnés), ou un
/// nombre.
class PayrollHeroTile {
  final IconData icon;
  final String label;
  final Color accent;
  final List<BannerTileValue> values;
  final String detail;

  /// Le filtre que la tuile pose ; `null` : elle ne mène nulle part.
  final VoidCallback? onTap;
  final bool selected;

  const PayrollHeroTile({
    required this.icon,
    required this.label,
    required this.accent,
    required this.values,
    required this.detail,
    this.onTap,
    this.selected = false,
  });

  /// Un montant par devise ; 0 dans la première quand il n'y a rien.
  static List<BannerTileValue> money(
    List<String> currencies,
    int Function(String currency) sum,
  ) {
    final shown = [
      for (final currency in currencies)
        if (sum(currency) != 0) currency,
    ];
    return [
      for (final currency in shown.isEmpty ? currencies.take(1) : shown)
        BannerTileValue(
          sum(currency),
          (v) => PayrollLabels.money(v.round(), currency),
        ),
    ];
  }

  static List<BannerTileValue> count(int value) => [
    BannerTileValue(value, (v) => '${v.round()}'),
  ];
}

/// Le bandeau des écrans RH · Paie v2 : titre et phrase, puis une ligne de
/// faits avec l'action de la page, puis les tuiles qui filtrent la liste.
class PayrollHero extends StatelessWidget {
  final String title;
  final String intro;

  /// La largeur reçue par la page.
  final double width;

  /// « 12 agents concernés · dollars », et ce qui s'y pose à côté.
  final List<Widget> facts;
  final Widget? action;

  /// Vide pendant la lecture, et en erreur.
  final List<PayrollHeroTile> tiles;

  const PayrollHero({
    super.key,
    required this.title,
    required this.intro,
    required this.width,
    this.facts = const [],
    this.action,
    this.tiles = const [],
  });

  static final TextStyle factStyle = AppTypography.bodyMedium.copyWith(
    color: AppColors.kubaBannerOn,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final narrow = width < AppBreakpoints.dataTableCardsMax;
    return KubaBanner(
      child: Padding(
        padding: narrow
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
            KubaBannerOvertitle(l10n.menuHrPayroll),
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
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppDimensions.depHeroTextMax,
                ),
                child: Text(
                  intro,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.kubaBannerOnMuted,
                  ),
                ),
              ),
            ),
            if (facts.isNotEmpty || action != null) ...[
              const SizedBox(height: AppSpacing.lg),
              const Divider(
                height: 1,
                color: AppColors.calendarBannerTileBorder,
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.sm,
                children: [
                  Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: facts,
                  ),
                  ?action,
                ],
              ),
            ],
            if (tiles.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              PayrollHeroTiles(tiles: tiles, width: width),
            ],
          ],
        ),
      ),
    );
  }
}

/// Les tuiles sur un rang, ou deux par deux.
class PayrollHeroTiles extends StatelessWidget {
  final List<PayrollHeroTile> tiles;
  final double width;

  const PayrollHeroTiles({super.key, required this.tiles, required this.width});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final perRow = width >= AppBreakpoints.payrollHeroTilesInRowMin
        ? tiles.length
        : 2;
    final narrow = width < AppBreakpoints.dataTableCardsMax;
    final gap = narrow ? AppSpacing.sm : AppSpacing.md;
    return Column(
      children: [
        for (var i = 0; i < tiles.length; i += perRow) ...[
          if (i > 0) SizedBox(height: gap),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var j = i; j < i + perRow && j < tiles.length; j++) ...[
                  if (j > i) SizedBox(width: gap),
                  Expanded(child: _tile(l10n, tiles[j], narrow)),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _tile(AppLocalizations l10n, PayrollHeroTile tile, bool narrow) =>
      BannerTile(
        icon: tile.icon,
        label: tile.label,
        accent: tile.accent,
        values: tile.values,
        detail: tile.detail,
        onTap: tile.onTap,
        headArrow: true,
        pressable: true,
        selected: tile.selected,
        labelLines: narrow ? 3 : 2,
        semanticsLabel: l10n.finDashTileA11y(
          tile.label,
          [for (final v in tile.values) v.format(v.value)].join(' + '),
          tile.detail,
        ),
      );
}
