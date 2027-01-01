import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_mention_look.dart';
import 'package:school_app_flutter/core/components/results/results_mention.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_format.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_tones.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/grid/palmares_grade_cells.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/palmares_grid_cells.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les largeurs de la partie qui défile, étirées à la place disponible.
class PalmaresGradeColumns {
  /// Par `ligneId` : un nom long élargit sa colonne au lieu de se couper.
  final Map<String, double> branches;
  final double total;
  final double percent;
  final double mention;

  const PalmaresGradeColumns({
    required this.branches,
    required this.total,
    required this.percent,
    required this.mention,
  });

  double get branchesWidth => branches.values.fold(0, (a, b) => a + b);

  double get tail => total + percent + mention;
}

/// La partie qui défile d'une ligne d'élève : une case par branche, Total,
/// %, Mention. Un non classé tient sur une seule case pleine largeur.
class PalmaresGradeRow extends StatelessWidget {
  final PalmaresEleve eleve;
  final List<PalmaresBranche> branches;
  final PalmaresCellMode mode;
  final String? sortedLigneId;
  final String porteeLibelle;
  final PalmaresGradeColumns columns;
  final double height;
  final bool hovered;
  final bool stripe;

  const PalmaresGradeRow({
    super.key,
    required this.eleve,
    required this.branches,
    required this.mode,
    required this.sortedLigneId,
    required this.porteeLibelle,
    required this.columns,
    required this.height,
    required this.hovered,
    required this.stripe,
  });

  static const _cellPadding = EdgeInsets.symmetric(horizontal: AppSpacing.sm);
  static const _boxPadding = EdgeInsets.symmetric(horizontal: AppSpacing.xs);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = columns;
    if (eleve.nonClasse) {
      return PalmaresGridBox(
        width: c.branchesWidth + c.tail,
        height: height,
        color: AppColors.rpvUnrankedWash,
        alignment: Alignment.centerLeft,
        padding: _cellPadding,
        child: Text(
          l10n.rplGridUnranked(porteeLibelle),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: muted,
        ),
      );
    }
    final duration = resultsMotion(context) ? AppMotion.fast : Duration.zero;
    final surface = hovered
        ? AppColors.rtbHoverWash
        : stripe
        ? AppColors.rpvRowWash
        : AppColors.surfaceRaised;
    Widget box(double width, Widget child, {Alignment? alignment}) =>
        AnimatedContainer(
          duration: duration,
          color: surface,
          child: PalmaresGridBox(
            width: width,
            height: height,
            divider: false,
            alignment: alignment ?? Alignment.center,
            padding: alignment == null ? _boxPadding : _cellPadding,
            child: child,
          ),
        );
    final pct = eleve.pourcentage;
    return Row(
      children: [
        for (final b in branches)
          PalmaresGradeBox(
            cell: eleve.caseOf(b.ligneId),
            branch: b,
            mode: mode,
            sorted: b.ligneId == sortedLigneId,
            rowHovered: hovered,
            stripe: stripe,
            width: c.branches[b.ligneId]!,
            height: height,
          ),
        box(c.total, _total(eleve)),
        box(
          c.percent,
          alignment: Alignment.centerRight,
          Text(
            pct == null
                ? PalmaresFormat.dash
                : l10n.palmaresPercentValue(PalmaresFormat.unit(pct)),
            style: figures(
              PalmaresTones.isBelow(pct)
                  ? AppColors.rpvRedInk
                  : AppColors.bleuProfond,
              FontWeight.w700,
            ),
          ),
        ),
        box(
          c.mention,
          alignment: Alignment.centerLeft,
          Text(
            pct == null
                ? PalmaresFormat.dash
                : ResultsMentionLook.label(l10n, eleve.mention),
            style: AppTypography.labelMedium.copyWith(
              letterSpacing: 0,
              color: pct == null
                  ? AppColors.textMuted
                  : palmaresMentionLook(eleve.mention).ink,
            ),
          ),
        ),
      ],
    );
  }

  /// « 343 » en gras, « /440 » dessous : le total sur le maximum **de
  /// l'élève** (une branche dispensée le baisse).
  static Widget _total(PalmaresEleve e) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        PalmaresFormat.score(e.total),
        style: figures(AppColors.textPrimary, FontWeight.w700),
      ),
      if (e.total != null && e.max != null)
        Text(
          '/${PalmaresFormat.score(e.max)}',
          style: AppTypography.labelSmall.copyWith(color: AppColors.textMuted),
        ),
    ],
  );

  static final muted = AppTypography.labelLarge.copyWith(
    color: AppColors.textMuted,
  );

  static TextStyle figures(Color color, FontWeight weight) =>
      AppTypography.labelLarge.copyWith(
        color: color,
        fontWeight: weight,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}
