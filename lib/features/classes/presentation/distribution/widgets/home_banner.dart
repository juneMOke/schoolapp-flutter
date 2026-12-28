import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_pill.dart';
import 'package:school_app_flutter/core/components/dashboard/banner_tile.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/classes/domain/board/level_distribution_filter.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/distribution_banner.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'accueil : combien attendent, et des tuiles qui filtrent les niveaux.
class DistributionHomeBanner extends StatelessWidget {
  /// `null` : les niveaux se lisent, ou ne montrent que les classes d'un
  /// enseignant.
  final LevelCounts? counts;
  final String? yearName;
  final LevelFilter filter;
  final ValueChanged<LevelFilter> onFilter;

  const DistributionHomeBanner({
    super.key,
    required this.counts,
    required this.yearName,
    required this.filter,
    required this.onFilter,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final counts = this.counts;
    final narrow =
        MediaQuery.sizeOf(context).width < AppBreakpoints.detailCompactMax;
    BannerTile tile(
      LevelFilter target, {
      required IconData icon,
      required String label,
      required String detail,
      int? value,
      bool selectable = true,
      Color? ink,
    }) {
      final shown = value ?? counts!.of(target);
      return BannerTile(
        icon: icon,
        label: label.toUpperCase(),
        accent: AppColors.orDoux,
        valueInk: ink,
        values: [BannerTileValue(shown, (v) => '${v.round()}')],
        detail: detail,
        semanticsLabel: l10n.clsRepTileSemantics(label, '$shown', detail),
        headArrow: true,
        pressable: true,
        labelLines: 2,
        selected: selectable && filter == target,
        onTap: () => onFilter(target),
      );
    }

    return DistributionBanner(
      overtitle: l10n.clsRepOvertitle,
      title: l10n.clsRepTitle,
      phrase: l10n.clsRepIntro,
      pills: [
        KubaBannerPill(
          icon: Icons.grid_view_rounded,
          text: switch (yearName) {
            final year? => l10n.clsRepCriterionYear(year),
            null => l10n.clsRepCriterion,
          },
        ),
      ],
      tiles: counts == null
          ? const []
          : [
              tile(
                LevelFilter.toTreat,
                icon: Icons.person_add_alt_outlined,
                label: l10n.clsRepTileUnplaced,
                value: counts.unplaced,
                detail: counts.unplaced == 0
                    ? l10n.clsRepTileUnplacedNone
                    : l10n.clsRepTileUnplacedSome,
                selectable: false,
                ink: AppColors.orDoux,
              ),
              tile(
                LevelFilter.toTreat,
                icon: Icons.warning_amber_rounded,
                label: l10n.clsRepTileToTreat,
                detail: l10n.clsRepTileToTreatDetail,
              ),
              tile(
                LevelFilter.distributed,
                icon: Icons.check_circle_outline_rounded,
                label: l10n.clsRepTileDistributed,
                detail: l10n.clsRepTileDistributedDetail,
              ),
              if (!narrow)
                tile(
                  LevelFilter.single,
                  icon: Icons.check_rounded,
                  label: l10n.clsRepTileSingle,
                  detail: l10n.clsRepTileSingleDetail,
                ),
            ],
    );
  }
}
