import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_gender.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';

/// La couleur et l'icône d'un cycle.
class CycleTone {
  final Color color;
  final IconData icon;

  const CycleTone._(this.color, this.icon);

  Color get soft => color.withValues(alpha: AppDimensions.clsRepSoftAlpha);

  static CycleTone of(CycleFamily family) => switch (family) {
    CycleFamily.maternelle => const CycleTone._(
      AppColors.classesChipGirlsFg,
      Icons.auto_awesome_outlined,
    ),
    CycleFamily.primaire => const CycleTone._(
      AppColors.vertSavane,
      Icons.menu_book_outlined,
    ),
    CycleFamily.cteb => const CycleTone._(
      AppColors.info,
      Icons.layers_outlined,
    ),
    CycleFamily.humanites => const CycleTone._(
      AppColors.gestureWarn,
      Icons.school_outlined,
    ),
    CycleFamily.other => const CycleTone._(
      AppColors.bleuArdoise,
      Icons.class_outlined,
    ),
  };
}

/// L'état d'un niveau : le bord de sa carte, sa pastille.
class LevelStatusTone {
  final Color edge;
  final Color ink;
  final Color fill;
  final IconData icon;

  const LevelStatusTone._({
    required this.edge,
    required this.ink,
    required this.fill,
    required this.icon,
  });

  static LevelStatusTone of(LevelDistribution distribution) =>
      switch (distribution) {
        LevelDistribution.toDistribute => const LevelStatusTone._(
          edge: AppColors.terreCuite,
          ink: AppColors.terreCuite,
          fill: AppColors.terreCuiteSoft,
          icon: Icons.group_outlined,
        ),
        LevelDistribution.newcomers => const LevelStatusTone._(
          edge: AppColors.gestureWarn,
          ink: AppColors.gestureWarn,
          fill: AppColors.gestureWarnSoft,
          icon: Icons.person_add_alt_outlined,
        ),
        LevelDistribution.uneven => const LevelStatusTone._(
          edge: AppColors.orDoux,
          ink: AppColors.gestureWarn,
          fill: AppColors.gestureWarnSoft,
          icon: Icons.warning_amber_rounded,
        ),
        LevelDistribution.balanced => const LevelStatusTone._(
          edge: AppColors.gestureOk,
          ink: AppColors.gestureOk,
          fill: AppColors.gestureOkSoft,
          icon: Icons.check_circle_outline_rounded,
        ),
        LevelDistribution.single => const LevelStatusTone._(
          edge: AppColors.borderStrong,
          ink: AppColors.gestureNeutral,
          fill: AppColors.gestureNeutralSoft,
          icon: Icons.check_rounded,
        ),
        LevelDistribution.noClass => const LevelStatusTone._(
          edge: AppColors.gestureWarn,
          ink: AppColors.gestureWarn,
          fill: AppColors.gestureWarnSoft,
          icon: Icons.warning_amber_rounded,
        ),
      };
}

extension ClassGenderTone on ClassGender {
  Color get color => switch (this) {
    ClassGender.female => AppColors.terreCuite,
    ClassGender.male => AppColors.bleuArdoise,
    ClassGender.other => AppColors.gestureNeutral,
  };

  Color get soft => switch (this) {
    ClassGender.female => AppColors.terreCuiteSoft,
    ClassGender.male => AppColors.bleuArdoiseSoft,
    ClassGender.other => AppColors.gestureNeutralSoft,
  };

  IconData get icon => switch (this) {
    ClassGender.female => Icons.female_rounded,
    ClassGender.male => Icons.male_rounded,
    ClassGender.other => Icons.remove_rounded,
  };
}
