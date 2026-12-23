import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les quatre chiffres de l'école (R3), quel que soit le filtre des onglets :
/// moyenne et réussite au temps choisi, puis la saisie de l'étape en cours —
/// ou, l'année finie, ses périodes clôturées.
class ResultsHeroFigures extends StatelessWidget {
  final ResultsDashboard dashboard;

  const ResultsHeroFigures({super.key, required this.dashboard});

  @override
  Widget build(BuildContext context) {
    final tiles = _tiles(AppLocalizations.of(context)!);
    final twoByTwo = ResultsHero.isNarrow(context);
    Widget row(int from, int to) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = from; i < to; i++) ...[
            if (i > from)
              SizedBox(width: twoByTwo ? AppSpacing.sm : AppSpacing.md),
            Expanded(
              child: EtRiseIn(
                delay: AppMotion.panelStep * (i + 4),
                child: tiles[i],
              ),
            ),
          ],
        ],
      ),
    );
    if (!twoByTwo) return row(0, 4);
    return Column(
      children: [
        row(0, 2),
        const SizedBox(height: AppSpacing.sm),
        row(2, 4),
      ],
    );
  }

  List<Widget> _tiles(AppLocalizations l10n) {
    final header = dashboard.entete;
    final school = dashboard.ecole;
    final fill = school?.remplissage;
    final empty = header.vide;
    final time = dashboard.caseOf(header.cibleKey)?.code ?? header.cibleLibelle;
    final scope = school?.cycleLibelle ?? l10n.rdWholeSchool;
    String of(String Function(String) label, String bare, String code) =>
        code.isEmpty ? bare : label(code);
    final cases = {for (final c in dashboard.allCases) c.cibleKey: c}.values;
    final closed = cases.where((c) => c.statut.isClosed).length;
    return [
      _Tile(
        label: l10n.rdTileAverage(time),
        value: school?.moyenne,
        unit: '%',
        delta: school?.comparaison?.moyenneDeltaPts,
        percent: school?.moyenne,
        color: AppColors.rdTileAverage,
        detail: header.provisoire
            ? l10n.rdProvisional(scope)
            : l10n.rdFinal(scope),
      ),
      _Tile(
        label: l10n.rdTilePassRate,
        value: school?.tauxReussite,
        unit: '%',
        delta: school?.comparaison?.tauxDeltaPts,
        percent: school?.tauxReussite,
        color: AppColors.rdTileRate,
        detail: school == null ? '' : l10n.rdPassing(school.reussites),
      ),
      if (fill == null && school != null)
        _Tile(
          label: l10n.rdTileClosed,
          value: closed.toDouble(),
          unit: '/ ${cases.length}',
          percent: cases.isEmpty ? null : 100 * closed / cases.length,
          color: AppColors.orDoux,
          detail: l10n.rdTileYearOver,
        )
      else
        _Tile(
          label: of(l10n.rdTileReady, l10n.rdFigReadyClasses, fill?.code ?? ''),
          value: empty ? null : fill?.ready.toDouble(),
          unit: empty || fill == null ? '' : '/ ${fill.classes}',
          percent: empty || fill == null || fill.classes == 0
              ? null
              : 100 * fill.ready / fill.classes,
          color: AppColors.orDoux,
          detail: empty || fill == null
              ? ''
              : l10n.rdToComplete(fill.classes - fill.ready),
        ),
      if (fill == null && school != null)
        _Tile(
          label: l10n.rtbFigureEntry,
          value: 100,
          unit: '%',
          percent: 100,
          color: AppColors.rdTileEntry,
          detail: l10n.rdTileYearClosed,
        )
      else
        _Tile(
          label: of(l10n.rdTileEntry, l10n.rtbFigureEntry, fill?.code ?? ''),
          value: empty ? null : fill?.percent?.toDouble(),
          unit: '%',
          percent: empty ? null : fill?.percent?.toDouble(),
          color: AppColors.rdTileEntry,
          detail: empty || fill == null ? '' : l10n.rdMissing(fill.missing),
        ),
    ];
  }
}

class _Tile extends StatelessWidget {
  final String label;
  final double? value;
  final String unit;
  final double? delta;
  final double? percent;
  final Color color;
  final String detail;

  const _Tile({
    required this.label,
    required this.value,
    required this.unit,
    required this.percent,
    required this.color,
    required this.detail,
    this.delta,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.kubaBannerOnMuted,
      fontWeight: FontWeight.w400,
    );
    final points = delta == null ? null : ResultsFormat.deltaPoints(delta!);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: ResultsHero.isNarrow(context)
            ? AppSpacing.md
            : AppDimensions.rdTilePad,
        vertical: ResultsHero.isNarrow(context)
            ? AppDimensions.rdFriseGap
            : AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.kubaBannerTile,
        borderRadius: BorderRadius.circular(AppDimensions.rdTileRadius),
        border: Border.all(color: AppColors.calendarBannerTileBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: muted,
          ),
          const SizedBox(height: AppSpacing.xs / 2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.bottomStart,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      ResultsCount(
                        value: value,
                        format: ResultsFormat.whole,
                        style: AppTypography.rdTileFigure.copyWith(
                          fontSize: ResultsHero.isNarrow(context)
                              ? AppTypography.rdSerif.fontSize
                              : null,
                          color: AppColors.kubaBannerOn,
                        ),
                      ),
                      if (unit.isNotEmpty && value != null) ...[
                        const SizedBox(width: AppSpacing.tight),
                        Text(
                          unit,
                          style: AppTypography.resultsBannerText.copyWith(
                            color: AppColors.kubaBannerOnMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (points != null) ...[
                const SizedBox(width: AppSpacing.xs),
                Text(
                  l10n.rtbDeltaPts(points > 0 ? '+$points' : '$points'),
                  style: AppTypography.labelMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: points < 0
                        ? AppColors.resultsBannerDanger
                        : AppColors.rdTileUp,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.tight - 1),
          ResultsGauge(
            percent: percent,
            color: color,
            track: AppColors.rdTileTrack,
            height: AppDimensions.rdTileGauge,
          ),
          const SizedBox(height: AppSpacing.tight - 1),
          Text(
            detail,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: muted.copyWith(fontSize: AppTypography.labelSmall.fontSize),
          ),
        ],
      ),
    );
  }
}
