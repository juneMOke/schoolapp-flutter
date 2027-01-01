import 'package:school_app_flutter/features/palmares/presentation/widgets/grid/palmares_branch_cells.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/grid/palmares_grade_widths.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_min_width_scroll.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_format.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/grid/palmares_grade_frozen.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/grid/palmares_grade_row.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/grid/palmares_grid_hover.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/palmares_grid_cells.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La table de la grille v1 (P12) : deux rangées d'en-tête (domaines puis
/// branches), Place et Élève figés, une case par branche, Total sur le
/// maximum de l'élève, %, Mention, pied « Moyenne de la
/// classe ». Rendu de la maquette v-grille : en-têtes gris froid, filet
/// bleu profond, noms entiers.
class PalmaresGradeTable extends StatefulWidget {
  final Palmares palmares;
  final PalmaresCellMode mode;
  final String? sortedLigneId;
  final ValueChanged<String> onSort;

  const PalmaresGradeTable({
    super.key,
    required this.palmares,
    required this.mode,
    required this.sortedLigneId,
    required this.onSort,
  });

  @override
  State<PalmaresGradeTable> createState() => _PalmaresGradeTableState();
}

class _PalmaresGradeTableState extends State<PalmaresGradeTable> {
  final _hover = PalmaresGridHover();

  @override
  void dispose() {
    _hover.dispose();
    super.dispose();
  }

  Palmares get palmares => widget.palmares;
  PalmaresCellMode get mode => widget.mode;
  String? get sortedLigneId => widget.sortedLigneId;

  /// L'ordre du serveur ; trié par une branche, le meilleur % d'abord, les
  /// cases non comptées en dernier, l'ordre du serveur pour départager.
  List<PalmaresEleve> get _rows {
    final ligne = sortedLigneId;
    final rows = [...palmares.eleves];
    if (ligne == null) return rows;
    final index = {for (final (i, e) in rows.indexed) e.studentId: i};
    rows.sort((a, b) {
      final va = a.caseOf(ligne).pourcentage;
      final vb = b.caseOf(ligne).pourcentage;
      if (va != vb) {
        if (va == null) return 1;
        if (vb == null) return -1;
        return vb.compareTo(va);
      }
      return index[a.studentId]!.compareTo(index[b.studentId]!);
    });
    return rows;
  }

  @override
  Widget build(BuildContext context) => PalmaresGridHoverScope(
    hover: _hover,
    child: LayoutBuilder(builder: (context, c) => _table(context, c.maxWidth)),
  );

  Widget _table(BuildContext context, double width) {
    final l10n = AppLocalizations.of(context)!;
    final g = PalmaresGradeGeometry.of(context, width);
    final scale = g.scale;
    final partH = g.partH, headH = g.headH, rowH = g.rowH, footH = g.footH;
    final widths = PalmaresGradeWidths.of(context, palmares, mode);
    final totalW = AppDimensions.palmaresGridTotal * scale;
    final pctW = AppDimensions.rpvGridPercent * scale;
    final mentionW = AppDimensions.rplGridMention * scale;
    final branches = palmares.branches;
    final needed =
        widths.values.fold(0.0, (a, b) => a + b) + totalW + pctW + mentionW;
    final rows = _rows;
    final entete = palmares.entete;
    const head = PalmaresGridBox.headerSurface;
    const rule = PalmaresGridBox.headerRule;
    const cellPadding = EdgeInsets.symmetric(horizontal: AppSpacing.sm);

    Widget scrolling(double available) {
      final stretch = available > needed ? available / needed : 1.0;
      final columns = PalmaresGradeColumns(
        branches: {for (final e in widths.entries) e.key: e.value * stretch},
        total: totalW * stretch,
        percent: pctW * stretch,
        mention: mentionW * stretch,
      );
      final tw = columns.total, pw = columns.percent, mw = columns.mention;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (final partie in palmares.parties)
                if (partie.branches.isNotEmpty)
                  PalmaresGridBox(
                    width: partie.branches.fold(
                      0,
                      (a, b) => a + columns.branches[b.ligneId]!,
                    ),
                    height: partH,
                    color: head,
                    child: PalmaresPartLabel(partie.libelle),
                  ),
              PalmaresGridBox(
                width: tw + pw + mw,
                divider: false,
                height: partH,
                color: head,
                child: const SizedBox.shrink(),
              ),
            ],
          ),
          Row(
            children: [
              for (final b in branches)
                PalmaresBranchHeader(
                  branch: b,
                  sorted: b.ligneId == sortedLigneId,
                  width: columns.branches[b.ligneId]!,
                  height: headH,
                  onSort: widget.onSort,
                ),
              PalmaresGridBox(
                width: tw,
                divider: false,
                height: headH,
                color: head,
                bottom: rule,
                alignment: Alignment.bottomCenter,
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: PalmaresHeaderLabel(
                  l10n.palmaresColTotal,
                  sub: l10n.rplGridTotalSub,
                ),
              ),
              PalmaresGridBox(
                width: pw,
                divider: false,
                height: headH,
                color: head,
                bottom: rule,
                alignment: Alignment.bottomCenter,
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: PalmaresHeaderLabel(l10n.palmaresColPercent),
              ),
              PalmaresGridBox(
                width: mw,
                divider: false,
                height: headH,
                color: head,
                bottom: rule,
                alignment: Alignment.bottomLeft,
                padding: const EdgeInsets.only(
                  left: AppSpacing.sm,
                  bottom: AppSpacing.sm,
                ),
                child: PalmaresHeaderLabel(l10n.rplGridMention),
              ),
            ],
          ),
          for (final (i, eleve) in rows.indexed)
            PalmaresGridRowFrame(
              studentId: eleve.studentId,
              index: i,
              replayKey: sortedLigneId,
              builder: (hovered) => PalmaresGradeRow(
                eleve: eleve,
                branches: branches,
                mode: mode,
                sortedLigneId: sortedLigneId,
                porteeLibelle: entete.porteeLibelle,
                columns: columns,
                height: eleve.nonClasse ? g.unrankedH : rowH,
                stripe: i.isOdd,
                hovered: hovered,
              ),
            ),
          Row(
            children: [
              for (final b in branches)
                PalmaresGridBox(
                  width: columns.branches[b.ligneId]!,
                  height: footH,
                  color: AppColors.rpvFootWash,
                  top: rule,
                  bottom: BorderSide.none,
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: PalmaresBranchFooter(branche: b, mode: mode),
                ),
              PalmaresGridBox(
                width: tw + pw + mw,
                height: footH,
                color: AppColors.rpvFootWash,
                top: rule,
                bottom: BorderSide.none,
                divider: false,
                alignment: Alignment.centerLeft,
                padding: cellPadding.copyWith(bottom: AppSpacing.sm),
                child: Text(
                  entete.moyenneClasse == null
                      ? PalmaresFormat.dash
                      : l10n.palmaresPercentValue(
                          PalmaresFormat.unit(entete.moyenneClasse),
                        ),
                  style: PalmaresGradeRow.figures(
                    AppColors.bleuProfond,
                    FontWeight.w700,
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
        PalmaresGradeFrozen(rows: rows, geometry: g, replayKey: sortedLigneId),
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
}
