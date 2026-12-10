import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';

/// Le rang : pastille or, argent, bronze pour 1 à 3 (C16), chiffre nu
/// ensuite, « — » pour un non classé.
class ClassResultsRankBadge extends StatelessWidget {
  final int? place;

  const ClassResultsRankBadge({super.key, required this.place});

  @override
  Widget build(BuildContext context) {
    final place = this.place;
    final style = AppTextStyles.body.copyWith(
      fontWeight: FontWeight.w600,
      color: AppColors.textSecondary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    // Pastilles pleines or, argent, bronze (maquette C16), comme le podium
    // du tableau de bord.
    final podium = switch (place) {
      1 => (AppColors.rtbGoldFrom, AppColors.rtbGoldTo, AppColors.rtbGold),
      2 => (
        AppColors.rtbSilverFrom,
        AppColors.rtbSilverTo,
        AppColors.rtbSilver,
      ),
      3 => (
        AppColors.rtbBronzeFrom,
        AppColors.rtbBronzeTo,
        AppColors.rtbBronze,
      ),
      _ => null,
    };
    if (podium == null) {
      return SizedBox(
        width: AppDimensions.rclRankBadge,
        child: Text(
          place?.toString() ?? '—',
          textAlign: TextAlign.center,
          style: style,
        ),
      );
    }
    final (Color from, Color to, Color ring) = podium;
    return Container(
      width: AppDimensions.rclRankBadge,
      height: AppDimensions.rclRankBadge,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [from, to],
        ),
        shape: BoxShape.circle,
        border: Border.all(color: ring),
      ),
      child: Text(
        '$place',
        style: style.copyWith(color: ring, fontWeight: FontWeight.w700),
      ),
    );
  }
}
