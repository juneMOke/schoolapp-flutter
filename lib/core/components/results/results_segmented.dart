import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';

/// Une bascule à deux ou trois choix (« Moyenne / Réussite », « Dans l'ordre
/// / Du meilleur »), comme la maquette : un rail papier, le choix actif en
/// pastille blanche ombrée, texte foncé et gras. Les autres restent en texte
/// secondaire sur le rail : le choix se lit sans ambiguïté. Cibles ≥ 48 dp.
class ResultsSegmented<T> extends StatelessWidget {
  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;

  /// Lignes d'un libellé ; 1 par défaut (rogné). Les onglets du palmarès
  /// passent à 2 au téléphone plutôt que de rogner (maquette).
  final int labelMaxLines;

  /// Un rail dessiné plus fin que sa cible de 48 dp (téléphone, maquette).
  final bool slim;

  /// Chaque choix prend la largeur de son libellé, au lieu de parts égales.
  final bool proportional;

  /// La bascule prend toute la largeur (téléphone).
  final bool expand;

  const ResultsSegmented({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    this.labelMaxLines = 1,
    this.slim = false,
    this.proportional = false,
    this.expand = false,
  });

  @override
  Widget build(BuildContext context) {
    final rail = BoxDecoration(
      color: AppColors.surfaceAlt,
      border: Border.all(color: AppColors.border),
      borderRadius: BorderRadius.circular(AppDimensions.rtbSegmentRadius),
    );
    if (slim) {
      return Stack(
        children: [
          Positioned.fill(
            top: _slimOverflow,
            bottom: _slimOverflow,
            child: DecoratedBox(decoration: rail),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.resultsSlimInset,
            ),
            child: _options(),
          ),
        ],
      );
    }
    return Container(
      constraints: const BoxConstraints(
        minHeight: AppDimensions.minTouchTarget,
      ),
      padding: const EdgeInsets.all(AppDimensions.rtbSegmentInset),
      decoration: rail,
      child: _options(),
    );
  }

  /// Ce que la cible dépasse du rail fin, en haut et en bas.
  static const _slimOverflow =
      (AppDimensions.minTouchTarget - AppDimensions.resultsSlimRail) / 2;

  Widget _options() {
    final row = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      children: [
        // Flexible : au téléphone (texte ×1,3), les choix se partagent la
        // largeur plutôt que de déborder.
        for (final (v, label) in options)
          Flexible(
            flex: proportional ? label.length + _labelPadding : 1,
            child: _Segment(
              label: label,
              maxLines: labelMaxLines,
              selected: v == value,
              slim: slim,
              onTap: () => onChanged(v),
            ),
          ),
      ],
    );
    // IntrinsicWidth : la largeur naturelle des choix, réduite seulement
    // quand la place manque (sans lui, Flexible étire la bascule).
    return expand ? row : IntrinsicWidth(child: row);
  }

  /// La marge d'un choix, comptée en caractères.
  static const _labelPadding = 4;
}

class _Segment extends StatelessWidget {
  final String label;
  final int maxLines;
  final bool selected;
  final bool slim;
  final VoidCallback onTap;

  const _Segment({
    required this.label,
    required this.maxLines,
    required this.selected,
    required this.slim,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(
      AppDimensions.rtbSegmentRadius - AppDimensions.rtbSegmentInset,
    );
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: selected ? null : onTap,
        borderRadius: radius,
        child: AnimatedContainer(
          duration: resultsMotion(context) ? AppMotion.fast : Duration.zero,
          curve: AppMotion.outCurve,
          margin: slim
              ? const EdgeInsets.symmetric(
                  vertical:
                      ResultsSegmented._slimOverflow +
                      AppDimensions.resultsSlimInset,
                )
              : null,
          constraints: BoxConstraints(
            minHeight: slim
                ? AppDimensions.resultsSlimRail -
                      2 * AppDimensions.resultsSlimInset
                : AppDimensions.minTouchTarget -
                      2 * AppDimensions.rtbSegmentInset,
          ),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingM - AppDimensions.spacingXS,
          ),
          decoration: BoxDecoration(
            color: selected ? AppColors.surfaceRaised : null,
            borderRadius: radius,
            boxShadow: selected
                ? const [
                    BoxShadow(
                      color: AppColors.rtbPanelShadow,
                      blurRadius: AppDimensions.rtbSegmentShadowBlur,
                      offset: Offset(0, AppDimensions.rtbSegmentShadowY),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            maxLines: maxLines,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(
              color: selected ? AppColors.textPrimary : AppColors.textSecondary,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
