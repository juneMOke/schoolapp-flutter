import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/academics_class_visual.dart';

/// La couleur d'une classe dans tout le module Cours : son rang parmi les
/// classes du professeur. Deux classes voisines n'ont jamais deux teintes
/// voisines ; le second bleu ne vient qu'après cinq autres.
abstract final class CoursClassTones {
  static const List<AcademicsClassVisual> _palette = [
    AcademicsClassVisual(
      accent: AppColors.bleuArdoise,
      soft: AppColors.bleuArdoiseSoft,
    ),
    AcademicsClassVisual(
      accent: AppColors.terreCuite,
      soft: AppColors.terreCuiteSoft,
    ),
    AcademicsClassVisual(
      accent: AppColors.vertSavane,
      soft: AppColors.accueilFinancesSoft,
    ),
    AcademicsClassVisual(
      accent: AppColors.coteDomainPrune,
      soft: AppColors.coteDomainPruneSoft,
    ),
    AcademicsClassVisual(
      accent: AppColors.clsListHumanitesInk,
      soft: AppColors.clsListHumanitesSoft,
    ),
    AcademicsClassVisual(
      accent: AppColors.info,
      soft: AppColors.accueilDisciplinesSoft,
    ),
  ];

  static AcademicsClassVisual forIndex(int index) =>
      _palette[index % _palette.length];
}
