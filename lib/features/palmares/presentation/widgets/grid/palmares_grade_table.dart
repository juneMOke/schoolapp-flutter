import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_mention.dart';
import 'package:school_app_flutter/core/components/results/results_status.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_min_width_scroll.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_format.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/grid/palmares_grade_cells.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/grid/palmares_grade_frozen.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_tones.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/palmares_grid_cells.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La table de la grille v1 (P12) : deux rangées d'en-tête (domaines puis
/// branches), Place et Élève figés, une case par branche, Total sur le
/// maximum de l'élève, %, Mention au-delà de 1240, pied « Moyenne de la
/// classe ». Rendu de la maquette v-grille : en-têtes gris froid, filet
/// bleu profond, noms entiers.
class PalmaresGradeTable extends StatelessWidget {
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
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, c) => _table(context, c.maxWidth));

  Widget _table(BuildContext context, double width) {
    final l10n = AppLocalizations.of(context)!;
    final g = PalmaresGradeGeometry.of(context, width);
    final scale = g.scale;
    final showMention = width >= AppBreakpoints.palmaresMentionColumnMin;
    final partH = g.partH, headH = g.headH, rowH = g.rowH, footH = g.footH;
    final branchW =
        AppDimensions.rplGridBranch *
        scale *
        (mode == PalmaresCellMode.notes ? 1 : 1.1);
    final totalW = AppDimensions.palmaresGridTotal * scale;
    final pctW = AppDimensions.palmaresGridPercent * scale;
    final mentionW = showMention ? AppDimensions.rplGridMention * scale : 0.0;
    final branches = palmares.branches;
    final needed = branches.length * branchW + totalW + pctW + mentionW;
    final rows = _rows;
    final entete = palmares.entete;
    const head = PalmaresGridBox.headerSurface;
    const rule = PalmaresGridBox.headerRule;
    const cellPadding = EdgeInsets.symmetric(horizontal: AppSpacing.sm);

    Widget scrolling(double available) {
      final stretch = available > needed ? available / needed : 1.0;
      final bw = branchW * stretch, tw = totalW * stretch;
      final pw = pctW * stretch, mw = mentionW * stretch;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (final partie in palmares.parties)
                if (partie.branches.isNotEmpty)
                  PalmaresGridBox(
                    width: bw * partie.branches.length,
                    height: partH,
                    color: head,
                    child: PalmaresPartLabel(partie.libelle),
                  ),
              PalmaresGridBox(
                width: tw + pw + mw,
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
                  width: bw,
                  height: headH,
                  onSort: onSort,
                ),
              PalmaresGridBox(
                width: tw,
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
                height: headH,
                color: head,
                bottom: rule,
                alignment: Alignment.bottomCenter,
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: PalmaresHeaderLabel(l10n.palmaresColPercent),
              ),
              if (showMention)
                PalmaresGridBox(
                  width: mw,
                  height: headH,
                  color: head,
                  bottom: rule,
                  alignment: Alignment.bottomCenter,
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: PalmaresHeaderLabel(l10n.rplGridMention),
                ),
            ],
          ),
          for (final eleve in rows)
            if (eleve.nonClasse)
              // Un non classé : une seule case sur toute la largeur.
              PalmaresGridBox(
                width: needed * stretch,
                height: rowH,
                color: PalmaresGradeFrozen.rowColor(eleve),
                alignment: Alignment.centerLeft,
                padding: cellPadding,
                child: Text(
                  l10n.rplGridUnranked(entete.porteeLibelle),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _muted,
                ),
              )
            else
              Row(
                children: [
                  for (final b in branches)
                    PalmaresGradeBox(
                      cell: eleve.caseOf(b.ligneId),
                      branch: b,
                      mode: mode,
                      sorted: b.ligneId == sortedLigneId,
                      width: bw,
                      height: rowH,
                    ),
                  PalmaresGridBox(
                    width: tw,
                    height: rowH,
                    color: AppColors.surfaceRaised,
                    child: _totalCell(eleve),
                  ),
                  PalmaresGridBox(
                    width: pw,
                    height: rowH,
                    color: AppColors.surfaceRaised,
                    alignment: Alignment.centerRight,
                    padding: cellPadding,
                    child: Text(
                      eleve.pourcentage == null
                          ? PalmaresFormat.dash
                          : l10n.palmaresPercentValue(
                              eleve.pourcentage!.round().toString(),
                            ),
                      style: _figures(
                        PalmaresTones.isBelow(eleve.pourcentage)
                            ? PalmaresTones.belowInk
                            : AppColors.bleuProfond,
                        FontWeight.w700,
                      ),
                    ),
                  ),
                  if (showMention)
                    PalmaresGridBox(
                      width: mw,
                      height: rowH,
                      color: AppColors.surfaceRaised,
                      child: eleve.pourcentage == null
                          ? Text(PalmaresFormat.dash, style: _muted)
                          : ResultsStatusTag(
                              look: ResultsMentionLook.tag(l10n, eleve.mention),
                            ),
                    ),
                ],
              ),
          Row(
            children: [
              for (final b in branches)
                PalmaresGridBox(
                  width: bw,
                  height: footH,
                  color: AppColors.bleuArdoiseSoft,
                  child: PalmaresBranchFooter(branche: b, mode: mode),
                ),
              PalmaresGridBox(
                width: tw + pw + mw,
                height: footH,
                color: AppColors.bleuArdoiseSoft,
                alignment: Alignment.centerLeft,
                padding: cellPadding,
                child: Text(
                  entete.moyenneClasse == null
                      ? PalmaresFormat.dash
                      : l10n.palmaresPercentValue(
                          entete.moyenneClasse!.round().toString(),
                        ),
                  style: _figures(AppColors.bleuProfond, FontWeight.w700),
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
        PalmaresGradeFrozen(rows: rows, geometry: g),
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

  /// « 343 » en gras, « /440 » dessous : le total sur le maximum **de
  /// l'élève** (une branche dispensée le baisse).
  static Widget _totalCell(PalmaresEleve e) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        PalmaresFormat.score(e.total),
        style: _figures(AppColors.textPrimary, FontWeight.w700),
      ),
      if (e.total != null && e.max != null)
        Text(
          '/${PalmaresFormat.score(e.max)}',
          style: AppTypography.labelSmall.copyWith(color: AppColors.textMuted),
        ),
    ],
  );

  static final _muted = AppTypography.labelLarge.copyWith(
    color: AppColors.textMuted,
  );

  static TextStyle _figures(Color color, FontWeight weight) =>
      AppTypography.labelLarge.copyWith(
        color: color,
        fontWeight: weight,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}
