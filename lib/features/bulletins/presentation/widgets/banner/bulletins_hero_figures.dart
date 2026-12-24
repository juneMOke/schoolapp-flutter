import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_scelle.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletins_preparation.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_tiles.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les quatre chiffres de l'étape (R6) : la remise d'une étape scellée, ou ce
/// qui manque avant de sceller.
class BulletinsHeroFigures extends StatelessWidget {
  final BulletinUnite unite;
  final List<BulletinUnite> unites;
  final List<BulletinScelle> bulletins;
  final BulletinsPreparation? preparation;

  const BulletinsHeroFigures({
    super.key,
    required this.unite,
    required this.unites,
    required this.bulletins,
    required this.preparation,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ResultsHeroTiles(
      tiles: unite.etat == BulletinUniteEtat.scellee
          ? _sealed(l10n)
          : _before(l10n),
    );
  }

  static double? _share(int part, int total) =>
      total == 0 ? null : 100 * part / total;

  List<Widget> _sealed(AppLocalizations l10n) {
    final total = bulletins.length;
    final handed = bulletins.where((b) => b.remis).length;
    final visible = bulletins.where((b) => b.visibleParents).length;
    final date = unite.scelleLe ?? bulletins.firstOrNull?.scelleLe;
    ResultsHeroTile of(String label, int n, Color color, String detail) =>
        ResultsHeroTile(
          label: label,
          value: total == 0 ? null : n.toDouble(),
          unit: '/ $total',
          percent: _share(n, total),
          color: color,
          detail: detail,
        );
    return [
      of(
        l10n.bulletinsRemiseDelivered,
        handed,
        AppColors.rdTileRate,
        l10n.bulletinsHanded,
      ),
      of(
        l10n.bulletinsVisible,
        visible,
        AppColors.rdTileAverage,
        l10n.bulletinsVisibleDetail,
      ),
      of(
        l10n.bulletinsRemisePending,
        total - handed,
        AppColors.resultsBannerDanger,
        l10n.bulletinsToHand,
      ),
      ResultsHeroTile(
        label: l10n.bulletinsSealedOnLabel,
        value: date?.day.toDouble(),
        unit: date == null ? '' : BulletinsFormat.day(date).substring(2),
        percent: total == 0 ? null : 100,
        color: AppColors.orDoux,
        detail: total == 0 ? '' : l10n.bulletinsNumbered(total),
      ),
    ];
  }

  List<Widget> _before(AppLocalizations l10n) {
    final p = preparation;
    final total = p?.total ?? 0;
    final missing = p?.parCours.fold<int>(0, (n, c) => n + c.eleves) ?? 0;
    final exam =
        p?.parCours.any((c) => c.colonne == PreparationColonne.examen) ?? false;
    final index = unites.indexWhere((u) => u.id == unite.id) + 1;
    return [
      ResultsHeroTile(
        label: l10n.bulletinsComplete,
        value: p?.complets.toDouble(),
        unit: '/ $total',
        percent: p == null ? null : _share(p.complets, total),
        color: AppColors.rdTileRate,
        detail: l10n.bulletinsCompleteDetail,
      ),
      ResultsHeroTile(
        label: l10n.bulletinsIncomplete,
        value: p?.bulletinsIncomplets.toDouble(),
        unit: l10n.bulletinsIncompleteUnit(p?.bulletinsIncomplets ?? 0),
        percent: p == null ? null : _share(p.bulletinsIncomplets, total),
        color: AppColors.resultsBannerDanger,
        detail: l10n.bulletinsIncompleteDetail,
      ),
      ResultsHeroTile(
        label: l10n.bulletinsMissing,
        value: p == null ? null : missing.toDouble(),
        unit: l10n.bulletinsMissingUnit(missing),
        percent: p == null ? null : (missing > 0 ? 100 : 0),
        color: AppColors.rdTileEntry,
        detail: exam
            ? l10n.bulletinsMissingExam
            : l10n.bulletinsMissingCourses(p?.parCours.length ?? 0),
      ),
      ResultsHeroTile(
        label: l10n.bulletinsStep,
        value: index.toDouble(),
        unit: '/ ${unites.length}',
        percent: _share(index, unites.length),
        color: AppColors.orDoux,
        detail: unites.prochaine?.id == unite.id
            ? l10n.bulletinsStepNext
            : l10n.bulletinsStepLater,
      ),
    ];
  }
}
