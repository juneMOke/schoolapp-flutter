import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_mention.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_proclamation.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_tiles.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les quatre chiffres du palmarès (R4) : à proclamer, distinction ou plus,
/// sous le seuil, non classés.
class PalmaresHeroFigures extends StatelessWidget {
  final PalmaresClassBlock block;
  final int seuil;

  const PalmaresHeroFigures({
    super.key,
    required this.block,
    required this.seuil,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ranked = block.elevesClasses;
    final below = ranked - block.reussites;
    int of(ResultsMention mention) =>
        block.eleves.where((e) => e.mention == mention).length;
    final top = of(ResultsMention.plusGrandeDistinction);
    final great = of(ResultsMention.grandeDistinction);
    final honours = top + great + of(ResultsMention.distinction);
    double? share(int n, int total) => total == 0 ? null : 100 * n / total;
    ResultsHeroTile tile(
      String label,
      int value,
      double? percent,
      Color color,
      String detail, {
      String? unit,
    }) => ResultsHeroTile(
      label: label,
      value: value.toDouble(),
      unit: unit ?? l10n.rpvFigStudents(value),
      percent: percent,
      color: color,
      detail: detail,
    );
    return ResultsHeroTiles(
      tiles: [
        tile(
          l10n.rpvFigProclaim,
          block.reussites,
          share(block.reussites, ranked),
          AppColors.rdTileRate,
          l10n.rpvFigPassed(seuil),
          unit: '/ $ranked',
        ),
        tile(
          l10n.rpvFigDistinction,
          honours,
          share(honours, ranked),
          AppColors.orDoux,
          l10n.rpvFigDistinctionDetail(top, great),
        ),
        tile(
          l10n.rclBelowThreshold,
          below,
          share(below, ranked),
          AppColors.resultsBannerDanger,
          l10n.rpvFigPrinted,
        ),
        tile(
          l10n.rplUnrankedTitle,
          block.nonClasses,
          share(block.nonClasses, block.effectif),
          AppColors.rdTileAverage,
          l10n.rpvFigNoGrade,
        ),
      ],
    );
  }
}
