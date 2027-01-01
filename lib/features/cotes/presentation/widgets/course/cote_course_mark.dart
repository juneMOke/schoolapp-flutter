import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/results/results_ring.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';

/// Où en est un cours (R4, R9) : un anneau qui se remplit, rouge avec une note
/// hors barème ; complet, il se ferme en disque vert coché, avec un halo.
class CoteCourseMark extends StatelessWidget {
  /// De 0 à 1.
  final double fraction;
  final bool complete;
  final bool invalid;
  final double size;

  const CoteCourseMark({
    super.key,
    required this.fraction,
    required this.complete,
    required this.invalid,
    this.size = AppDimensions.coteMark,
  });

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ResultsHalo(
      active: complete,
      color: AppColors.vertSavane,
      child: complete
          ? ResultsPop(
              child: SizedBox.square(
                dimension: size,
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    color: AppColors.vertSavane,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_rounded,
                    size: size * AppDimensions.coteMarkCheckRatio,
                    color: AppColors.textOnDark,
                  ),
                ),
              ),
            )
          : ResultsRing(
              // Pleine sans être complète (une note hors barème) : l'anneau
              // garde sa couleur, il ne se ferme pas en vert.
              fraction: fraction,
              size: size,
              stroke: AppDimensions.coteMarkStroke,
              color: invalid ? AppColors.error : AppColors.warning,
              completeColor: invalid ? AppColors.error : AppColors.vertSavane,
            ),
    ),
  );
}
