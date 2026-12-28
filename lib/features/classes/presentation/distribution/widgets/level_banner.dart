import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_pill.dart';
import 'package:school_app_flutter/core/components/dashboard/banner_tile.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/board/level_distribution_filter.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/helpers/distribution_labels.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/class_marks.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/distribution_banner.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau d'un niveau ouvert.
class LevelBanner extends StatelessWidget {
  final BoardLevel level;
  final CycleFamily family;

  /// Faux pour un enseignant : il ne lit que ses classes, l'état du niveau
  /// n'est pas le sien à juger.
  final bool complete;
  final VoidCallback onBack;

  const LevelBanner({
    super.key,
    required this.level,
    required this.family,
    required this.onBack,
    this.complete = true,
  });

  String _phrase(AppLocalizations l10n, bool narrow) {
    if (!complete) return l10n.clsRepLevelsOwnHint;
    return switch (level.distribution) {
      LevelDistribution.noClass => l10n.clsRepPhraseNoClass,
      LevelDistribution.single =>
        level.unplaced.isEmpty
            ? l10n.clsRepPhraseSingle
            : l10n.clsRepPhraseSingleTray,
      LevelDistribution.toDistribute => l10n.clsRepPhraseToDistribute,
      _ => narrow ? l10n.clsRepPhraseButton : l10n.clsRepPhraseDrag,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final narrow =
        MediaQuery.sizeOf(context).width < AppBreakpoints.detailCompactMax;
    final load = level.load;
    final suspended = level.suspendedCount;
    final classes = level.classes.length;
    int share(int part) =>
        load.total == 0 ? 0 : (part * 100 / load.total).round();
    BannerTile tile(
      IconData icon,
      String label,
      int value,
      String detail, [
      Color? ink,
    ]) => BannerTile(
      icon: icon,
      label: label.toUpperCase(),
      accent: AppColors.orDoux,
      valueInk: ink,
      headArrow: true,
      values: [BannerTileValue(value, (v) => '${v.round()}')],
      detail: detail,
      semanticsLabel: '$label : $value, $detail',
    );
    return DistributionBanner(
      overtitle: l10n.clsRepCycle(family, level.cycleName),
      title: level.name,
      phrase: _phrase(l10n, narrow),
      onBack: onBack,
      pills: [
        if (complete) LevelStatusPill(level),
        KubaBannerPill(
          icon: Icons.grid_view_rounded,
          text: l10n.clsRepCriterion,
        ),
      ],
      tiles: [
        tile(
          Icons.group_outlined,
          l10n.clsRepTileStudents,
          load.total,
          suspended == 0
              ? l10n.clsRepTileStudentsDetail
              : l10n.clsRepTileSuspended(suspended),
        ),
        tile(
          Icons.female_rounded,
          l10n.clsRepTileGirls,
          load.girls,
          l10n.clsRepPercent(share(load.girls)),
          AppColors.clsRepTileGirls,
        ),
        tile(
          Icons.male_rounded,
          l10n.clsRepTileBoys,
          load.boys,
          l10n.clsRepPercent(share(load.boys)),
          AppColors.clsRepTileBoys,
        ),
        tile(
          Icons.grid_view_rounded,
          l10n.clsRepTileClasses,
          classes,
          switch (classes) {
            0 => l10n.clsRepTileClassesNone,
            1 when complete => l10n.clsRepTileClassesAuto,
            _ => l10n.clsRepTileClassesEach((load.total / classes).round()),
          },
        ),
      ],
    );
  }
}
