import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Un choix de la bascule du bandeau.
typedef ResultsBannerOption<T> = ({T value, IconData icon, String label});

/// La bascule du bandeau sombre (« Par cours · Par élève ») : une pastille or
/// glisse vers le choix. [expand] : toute la largeur, au téléphone.
class ResultsBannerSwitch<T> extends StatelessWidget {
  final List<ResultsBannerOption<T>> options;
  final T selected;
  final ValueChanged<T> onSelected;
  final String semanticsLabel;
  final bool expand;

  const ResultsBannerSwitch({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    required this.semanticsLabel,
    this.expand = false,
  });

  @override
  Widget build(BuildContext context) {
    final n = options.length;
    final index = options
        .indexWhere((o) => o.value == selected)
        .clamp(0, n - 1);
    final row = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      children: [
        for (final option in options) Expanded(child: _option(context, option)),
      ],
    );
    return Semantics(
      container: true,
      label: semanticsLabel,
      explicitChildNodes: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.resultsBannerField,
          borderRadius: AppRadius.brPill,
          border: Border.all(color: AppColors.calendarBannerTileBorder),
        ),
        // Le choix répond sur toute la hauteur du rail ; seule la pastille est
        // en retrait.
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          child: Stack(
            children: [
              Positioned.fill(
                top: AppSpacing.xs,
                bottom: AppSpacing.xs,
                child: AnimatedAlign(
                  duration: resultsMotion(context)
                      ? AppMotion.modeSwitch
                      : Duration.zero,
                  curve: AppMotion.outCurve,
                  alignment: AlignmentDirectional(
                    n == 1 ? 0 : -1 + 2 * index / (n - 1),
                    0,
                  ),
                  child: FractionallySizedBox(
                    widthFactor: 1 / n,
                    heightFactor: 1,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.orDoux,
                        borderRadius: AppRadius.brPill,
                      ),
                    ),
                  ),
                ),
              ),
              if (expand) row else IntrinsicWidth(child: row),
            ],
          ),
        ),
      ),
    );
  }

  Widget _option(BuildContext context, ResultsBannerOption<T> option) {
    final on = option.value == selected;
    final ink = on ? AppColors.bleuProfond : AppColors.kubaBannerOnMuted;
    return Semantics(
      button: true,
      selected: on,
      inMutuallyExclusiveGroup: true,
      child: InkWell(
        borderRadius: AppRadius.brPill,
        onTap: on ? null : () => onSelected(option.value),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: pointerTarget(
              context,
              AppDimensions.resultsBannerButton,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(option.icon, size: AppDimensions.coteModeIcon, color: ink),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(
                    option.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.resultsBannerControl.copyWith(
                      color: ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
