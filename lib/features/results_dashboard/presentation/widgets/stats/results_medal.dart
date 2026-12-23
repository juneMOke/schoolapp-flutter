import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Une médaille ronde : or, argent, bronze aux trois premiers rangs, grise
/// ensuite.
class ResultsMedal extends StatelessWidget {
  final int place;
  final double size;
  final bool ringed;

  const ResultsMedal({
    super.key,
    required this.place,
    this.size = AppDimensions.rdRankMedal,
    this.ringed = false,
  });

  /// Le dégradé d'un rang ; `null` au-delà du troisième.
  static List<Color>? colorsOf(int place) => switch (place) {
    1 => AppColors.rdMedalGold,
    2 => AppColors.rdMedalSilver,
    3 => AppColors.rdMedalBronze,
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final colors = colorsOf(place);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colors == null ? AppColors.rdNeutralSoft : null,
        gradient: colors == null
            ? null
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: colors,
              ),
        border: ringed
            ? Border.all(color: AppColors.surfaceRaised, width: 2)
            : null,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '$place',
          style: AppTypography.labelMedium.copyWith(
            fontWeight: FontWeight.w700,
            color: switch (place) {
              1 => AppColors.rdMedalGoldInk,
              2 => AppColors.bleuProfond,
              3 => AppColors.rdMedalGoldInk,
              _ => AppColors.textSecondary,
            },
          ),
        ),
      ),
    );
  }
}
