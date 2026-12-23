import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Deux ou trois vues d'une même carte (« Les meilleures · Les moins bonnes »).
class ResultsBoardSegments<V> extends StatelessWidget {
  final V value;
  final List<(V value, String label)> items;
  final ValueChanged<V> onChanged;

  /// Un nombre en pastille après le libellé.
  final Map<V, int> counts;

  const ResultsBoardSegments({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.counts = const {},
  });

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: AppColors.rdNeutralSoft,
      borderRadius: AppRadius.brMd,
    ),
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.xs - 1),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [for (final (v, label) in items) _item(context, v, label)],
      ),
    ),
  );

  Widget _item(BuildContext context, V v, String label) {
    final on = v == value;
    const radius = BorderRadius.all(
      Radius.circular(AppDimensions.rdFriseCellRadius),
    );
    return Flexible(
      child: Semantics(
        button: true,
        selected: on,
        inMutuallyExclusiveGroup: true,
        child: AnimatedContainer(
          duration: resultsMotion(context) ? AppMotion.medium : Duration.zero,
          decoration: BoxDecoration(
            color: on ? AppColors.surfaceRaised : Colors.transparent,
            borderRadius: radius,
            boxShadow: on ? AppElevation.shadowKpi : null,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: radius,
              onTap: () => onChanged(v),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: pointerTarget(context, AppSpacing.xxl),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.rdTilePad - 1,
                  ),
                  child: Center(
                    widthFactor: 1,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.resultsBannerControl.copyWith(
                              color: on
                                  ? AppColors.bleuProfond
                                  : AppColors.textSecondary,
                              fontWeight: on
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                        if (counts[v] case final n?) ...[
                          const SizedBox(width: AppSpacing.sm),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: on
                                  ? AppColors.rdNeutralSoft
                                  : AppColors.surfaceRaised,
                              borderRadius: AppRadius.brPill,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.tight,
                                vertical: 1,
                              ),
                              child: Text(
                                '$n',
                                style: AppTypography.labelSmall.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: on
                                      ? AppColors.bleuProfond
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
