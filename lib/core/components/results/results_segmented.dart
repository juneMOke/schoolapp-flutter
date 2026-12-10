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

  const ResultsSegmented({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    this.labelMaxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(
        minHeight: AppDimensions.minTouchTarget,
      ),
      padding: const EdgeInsets.all(AppDimensions.rtbSegmentInset),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppDimensions.rtbSegmentRadius),
      ),
      // IntrinsicWidth : la largeur naturelle des choix, réduite seulement
      // quand la place manque (sans lui, Flexible étire la bascule).
      child: IntrinsicWidth(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Flexible : au téléphone (texte ×1,3), les choix se partagent la
            // largeur plutôt que de déborder.
            for (final (v, label) in options)
              Flexible(
                child: _Segment(
                  label: label,
                  maxLines: labelMaxLines,
                  selected: v == value,
                  onTap: () => onChanged(v),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  final String label;
  final int maxLines;
  final bool selected;
  final VoidCallback onTap;

  const _Segment({
    required this.label,
    required this.maxLines,
    required this.selected,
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
          constraints: const BoxConstraints(
            minHeight:
                AppDimensions.minTouchTarget -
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
