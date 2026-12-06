import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_min_width_scroll.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/listing_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_format.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/palmares_charts.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/palmares_grid_cells.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/palmares_grid_heading.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La grille du palmarès : un élève par ligne dans l'ordre du serveur (ou de
/// la branche choisie), une colonne par branche sous son abrégé, puis le total
/// et le pourcentage. Filets horizontaux et verticaux ; la place et l'élève
/// restent à l'écran quand les branches défilent.
class PalmaresGrid extends StatelessWidget {
  final Palmares palmares;
  final Map<String, String> codes;
  final PalmaresCellMode mode;
  final ValueChanged<PalmaresCellMode> onMode;
  final String? sortedLigneId;
  final ValueChanged<String> onSort;

  const PalmaresGrid({
    super.key,
    required this.palmares,
    required this.codes,
    required this.mode,
    required this.onMode,
    required this.sortedLigneId,
    required this.onSort,
  });

  /// L'ordre du serveur ; classé par une branche, la meilleure note d'abord,
  /// les cases vides en dernier, et la place pour départager.
  List<PalmaresEleve> get _rows {
    final rows = [...palmares.eleves];
    final ligne = sortedLigneId;
    if (ligne == null) return rows;
    rows.sort((a, b) {
      final va = a.totaux[ligne], vb = b.totaux[ligne];
      if (va == null || vb == null) {
        return va == null ? (vb == null ? 0 : 1) : -1;
      }
      return vb.compareTo(va);
    });
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    final tone = ListingTones.table;
    final sorted = palmares.branches
        .where((b) => b.ligneId == sortedLigneId)
        .firstOrNull;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brCard,
        border: Border.all(color: tone.border),
      ),
      child: ClipRRect(
        borderRadius: AppRadius.brCard,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PalmaresGridHeading(
              sortedName: sorted?.libelleCourt,
              mode: mode,
              onMode: onMode,
            ),
            LayoutBuilder(builder: _table),
            Padding(
              padding: AppSpacing.cardPadding,
              child: PalmaresCodesLegend(
                branches: palmares.branches,
                codes: codes,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _table(BuildContext context, BoxConstraints constraints) {
    final l10n = AppLocalizations.of(context)!;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final phone = constraints.maxWidth < AppBreakpoints.dataTableCardsMax;
    final placeW = AppDimensions.palmaresGridPlace * scale;
    final studentW = phone
        ? AppDimensions.palmaresGridStudentPhone
        : AppDimensions.palmaresGridStudent;
    final headH = AppDimensions.palmaresGridHeader * scale;
    final rowH = AppDimensions.palmaresGridRow * scale;
    final branches = palmares.branches;
    final branchW = AppDimensions.palmaresGridBranch * scale;
    final totalW = AppDimensions.palmaresGridTotal * scale;
    final pctW = AppDimensions.palmaresGridPercent * scale;
    final needed = branches.length * branchW + totalW + pctW;
    final rows = _rows;
    final tone = ListingTones.table;
    final header = tone.header;

    final frozen = Column(
      children: [
        Row(
          children: [
            PalmaresGridBox(
              width: placeW,
              height: headH,
              color: header,
              child: PalmaresHeaderLabel(l10n.palmaresGridPlace),
            ),
            PalmaresGridBox(
              width: studentW,
              height: headH,
              color: header,
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: PalmaresHeaderLabel(l10n.palmaresColStudent),
            ),
          ],
        ),
        for (final (i, eleve) in rows.indexed)
          Row(
            children: [
              PalmaresGridBox(
                width: placeW,
                height: rowH,
                color: _zebra(i),
                child: PalmaresPlaceBadge(eleve: eleve),
              ),
              PalmaresGridBox(
                width: studentW,
                height: rowH,
                color: _zebra(i),
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: PalmaresStudentCell(eleve: eleve),
              ),
            ],
          ),
      ],
    );

    Widget scrolling(double width) {
      final stretch = width > needed ? width / needed : 1.0;
      final bw = branchW * stretch, tw = totalW * stretch, pw = pctW * stretch;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (final b in branches)
                _branchHeader(l10n, b, bw, headH, header),
              PalmaresGridBox(
                width: tw,
                height: headH,
                color: AppColors.terreCuiteDark,
                child: PalmaresHeaderLabel(
                  l10n.palmaresColTotal,
                  sub: l10n.palmaresGridMax(
                    PalmaresFormat.score(palmares.maxTotal),
                  ),
                ),
              ),
              PalmaresGridBox(
                width: pw,
                height: headH,
                color: AppColors.terreCuiteDark,
                child: PalmaresHeaderLabel(l10n.palmaresColPercent),
              ),
            ],
          ),
          for (final (i, eleve) in rows.indexed)
            Row(
              children: [
                for (final b in branches) _score(eleve, b, bw, rowH, i),
                PalmaresGridBox(
                  width: tw,
                  height: rowH,
                  color: AppColors.surface,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                  child: Text(
                    PalmaresFormat.score(eleve.total),
                    style: _figures(AppColors.textPrimary, FontWeight.w700),
                  ),
                ),
                PalmaresGridBox(
                  width: pw,
                  height: rowH,
                  color: AppColors.surface,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                  child: Text(
                    eleve.pourcentage == null
                        ? PalmaresFormat.dash
                        : l10n.palmaresPercentValue(
                            PalmaresFormat.percent(eleve.pourcentage!),
                          ),
                    style: _figures(
                      PalmaresTones.isBelow(eleve.pourcentage)
                          ? PalmaresTones.belowInk
                          : AppColors.bleuProfond,
                      FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        frozen,
        Expanded(
          child: EteeloMinWidthScroll(
            minWidth: needed,
            child: LayoutBuilder(
              builder: (context, c) => scrolling(c.maxWidth),
            ),
          ),
        ),
      ],
    );
  }

  Widget _branchHeader(
    AppLocalizations l10n,
    PalmaresBranche b,
    double width,
    double height,
    Color header,
  ) {
    final sorted = b.ligneId == sortedLigneId;
    return Tooltip(
      message: b.libelleCourt,
      child: Semantics(
        button: true,
        selected: sorted,
        label: l10n.palmaresGridSortAction(b.libelleCourt),
        excludeSemantics: true,
        child: Material(
          color: sorted ? AppColors.bleuProfond : header,
          child: InkWell(
            onTap: () => onSort(b.ligneId),
            child: PalmaresGridBox(
              width: width,
              height: height,
              child: PalmaresHeaderLabel(
                codes[b.ligneId] ?? b.libelleCourt,
                sub: l10n.palmaresGridMax(PalmaresFormat.score(b.max)),
                sorted: sorted,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _score(
    PalmaresEleve eleve,
    PalmaresBranche b,
    double width,
    double height,
    int index,
  ) {
    final value = eleve.totaux[b.ligneId];
    final below = PalmaresTones.isBelow(
      value == null || b.max <= 0 ? null : value / b.max * 100,
    );
    return PalmaresGridBox(
      width: width,
      height: height,
      color: below
          ? PalmaresTones.belowSurface
          : b.ligneId == sortedLigneId
          ? AppColors.bleuArdoiseSoft
          : _zebra(index),
      child: PalmaresScoreCell(value: value, max: b.max, mode: mode),
    );
  }

  static Color _zebra(int index) =>
      index.isOdd ? ListingTones.table.zebra : AppColors.surfaceRaised;

  static TextStyle _figures(Color color, FontWeight weight) =>
      AppTypography.labelLarge.copyWith(
        color: color,
        fontWeight: weight,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}
