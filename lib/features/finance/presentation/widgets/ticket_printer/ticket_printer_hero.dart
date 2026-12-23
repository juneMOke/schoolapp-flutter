import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_overtitle.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_tile.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un repère du bandeau : ce qui est réglé, et si c'est en ordre.
class TicketPrinterMarker {
  final IconData icon;
  final String label;
  final String value;
  final String detail;

  /// Réglé (vert) ou encore à faire (or).
  final bool ready;

  const TicketPrinterMarker({
    required this.icon,
    required this.label,
    required this.value,
    required this.detail,
    required this.ready,
  });
}

/// Le bandeau : « Finances · impression », le titre, et d'un coup d'œil ce
/// qui est réglé — l'imprimante, les exemplaires, le carnet de reçus.
class TicketPrinterHero extends StatelessWidget {
  /// Vide pendant la première lecture.
  final List<TicketPrinterMarker> markers;

  const TicketPrinterHero({super.key, required this.markers});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, box) {
        final phone = box.maxWidth < AppBreakpoints.dataTableCardsMax;
        return KubaBanner(
          stripe: false,
          goldFilet: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              KubaBannerOvertitle(l10n.finPrinterOvertitle),
              const SizedBox(height: AppSpacing.xs),
              Semantics(
                header: true,
                child: Text(
                  l10n.subMenuTicketPrinter,
                  style: AppTypography.serifTitle.copyWith(
                    color: AppColors.kubaBannerOn,
                    fontSize: phone
                        ? AppDimensions.feBannerTitleCompact
                        : AppDimensions.finBillHeroTitle,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.finPrinterSubtitle,
                style: AppTypography.finance.copyWith(
                  color: AppColors.kubaBannerOnMuted,
                ),
              ),
              if (markers.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                _tiles(phone),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _tiles(bool phone) {
    final tiles = [
      for (final (i, marker) in markers.indexed)
        EtRiseIn(
          key: ValueKey('ticket-printer-marker-$i'),
          delay: etCascadeDelay(i, step: AppMotion.panelStep),
          child: _tile(marker),
        ),
    ];
    if (!phone) return _row(tiles, AppSpacing.md);
    // Au téléphone, l'imprimante d'abord ; les deux autres côte à côte.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        tiles.first,
        if (tiles.length > 1) _row(tiles.sublist(1), AppSpacing.sm),
      ],
    );
  }

  static Widget _row(List<Widget> tiles, double gap) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: gap,
      children: [for (final tile in tiles) Expanded(child: tile)],
    ),
  );

  Widget _tile(TicketPrinterMarker marker) => MergeSemantics(
    child: KubaBannerTile(
      compact: true,
      icon: marker.icon,
      label: marker.label,
      values: [marker.value],
      detail: marker.detail,
      edge: marker.ready ? AppColors.feeStatusPaidOnDark : AppColors.orDoux,
      valueColor: marker.ready ? AppColors.kubaBannerOn : AppColors.orDoux,
    ),
  );
}
