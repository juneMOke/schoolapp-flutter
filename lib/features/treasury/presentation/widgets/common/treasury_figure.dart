import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_tones.dart';

/// Des cases chiffrées à parts égales, trois de front au plus : autant que la
/// largeur en tient, toutes de la même hauteur dans une rangée.
class TreasuryFigureGrid extends StatelessWidget {
  final List<Widget> children;

  /// Colonnes prises par la dernière case (le solde, sous les autres).
  final int lastSpan;

  /// Une dernière rangée incomplète se partage toute la largeur.
  final bool fillLastRow;

  const TreasuryFigureGrid({
    super.key,
    required this.children,
    this.lastSpan = 1,
    this.fillLastRow = false,
  });

  static const _maxPerRow = 3;
  static const _gap = AppSpacing.sm;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final perRow =
          ((box.maxWidth + _gap) /
                  (AppDimensions.treasuryFigureMinWidth + _gap))
              .floor()
              .clamp(1, _maxPerRow);
      final rows = _rows(perRow);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, row) in rows.indexed) ...[
            if (i > 0) const SizedBox(height: _gap),
            _row(row, perRow, box.maxWidth),
          ],
        ],
      );
    },
  );

  List<List<(Widget, int)>> _rows(int perRow) {
    final rows = <List<(Widget, int)>>[];
    var used = perRow;
    for (final (i, child) in children.indexed) {
      final span = i == children.length - 1 ? lastSpan.clamp(1, perRow) : 1;
      if (used + span > perRow) {
        rows.add([]);
        used = 0;
      }
      rows.last.add((child, span));
      used += span;
    }
    return rows;
  }

  Widget _row(List<(Widget, int)> row, int perRow, double width) {
    final used = row.fold(0, (sum, cell) => sum + cell.$2);
    final columns = fillLastRow ? used : perRow;
    // Arrondi vers le bas : un reste flottant ferait déborder la rangée.
    final unit = ((width - _gap * (columns - 1)) / columns).floorToDouble();
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, (child, span)) in row.indexed) ...[
            if (i > 0) const SizedBox(width: _gap),
            SizedBox(width: unit * span + _gap * (span - 1), child: child),
          ],
        ],
      ),
    );
  }
}

/// Une case chiffrée : icône et libellé en capitales, montant exact.
class TreasuryFigure extends StatelessWidget {
  final IconData? icon;
  final String label;
  final String value;
  final TreasuryTone tone;

  /// À droite, sous le graphique ; à gauche ailleurs.
  final bool alignEnd;

  /// L'encre du montant ; `null` : celle du ton.
  final Color? valueInk;
  final double? valueSize;

  /// Après le montant (« ▲ +63 % »).
  final InlineSpan? trailing;

  const TreasuryFigure({
    super.key,
    this.icon,
    required this.label,
    required this.value,
    required this.tone,
    this.alignEnd = false,
    this.valueInk,
    this.valueSize,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppDimensions.treasuryFigurePadH,
      vertical: AppDimensions.treasuryFigurePadV,
    ),
    decoration: BoxDecoration(
      color: tone.soft,
      border: Border.all(color: tone.border),
      borderRadius: BorderRadius.circular(AppDimensions.treasuryFigureRadius),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon case final icon?) ...[
              Icon(icon, size: AppSpacing.md - 1, color: tone.ink),
              const SizedBox(width: AppSpacing.xs),
            ],
            Flexible(
              // Texte agrandi : le mot se réduit plutôt que de se couper.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  style: AppTypography.labelCaps.copyWith(color: tone.ink),
                ),
              ),
            ),
          ],
        ),
        // Un montant ne passe jamais à la ligne : trop long, il rétrécit.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: alignEnd ? Alignment.centerRight : Alignment.centerLeft,
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: AppTextStyles.moneyTabular.copyWith(
                    color: valueInk ?? tone.ink,
                    fontWeight: FontWeight.w700,
                    fontSize: valueSize,
                  ),
                ),
                ?trailing,
              ],
            ),
            softWrap: false,
          ),
        ),
      ],
    ),
  );
}
