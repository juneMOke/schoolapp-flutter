import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/type_evaluation.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/academics_class_visual.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/cours_class_tones.dart';

/// « 7A » sur la couleur de la classe, la même dans tout le module.
class CoursClassTile extends StatelessWidget {
  final String className;
  final int toneIndex;
  final double size;

  const CoursClassTile({
    super.key,
    required this.className,
    required this.toneIndex,
    this.size = AppDimensions.crsTile,
  });

  @override
  Widget build(BuildContext context) => _Tile(
    size: size,
    color: CoursClassTones.forIndex(toneIndex).accent,
    child: Padding(
      padding: const EdgeInsets.all(AppDimensions.agendaTileGap / 2),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          ClassroomIdentity.fromName(className).tag,
          style: AppTypography.labelLarge.copyWith(
            fontSize: size * AppDimensions.crsTileTextPart,
            fontWeight: FontWeight.w700,
            color: AppColors.textOnDark,
          ),
        ),
      ),
    ),
  );
}

/// L'icône du type d'épreuve : interrogation bleue, devoir terre cuite, examen
/// bordeaux. [quiet] : au repos dans un choix, teinte claire.
class EvaluationTypeTile extends StatelessWidget {
  final TypeEvaluation type;
  final double size;
  final bool quiet;

  const EvaluationTypeTile({
    super.key,
    required this.type,
    this.size = AppDimensions.crsTile,
    this.quiet = false,
  });

  static ({Color color, Color soft}) tone(TypeEvaluation type) =>
      switch (type) {
        TypeEvaluation.devoir => (
          color: AppColors.academicsDevoir,
          soft: AppColors.academicsDevoirSoft,
        ),
        TypeEvaluation.examen => (
          color: AppColors.crsExam,
          soft: AppColors.crsExamSoft,
        ),
        TypeEvaluation.interro || TypeEvaluation.unknown => (
          color: AppColors.academicsInterro,
          soft: AppColors.academicsInterroSoft,
        ),
      };

  static IconData icon(TypeEvaluation type) => switch (type) {
    TypeEvaluation.devoir => Icons.assignment_outlined,
    TypeEvaluation.examen => Icons.school_outlined,
    TypeEvaluation.interro || TypeEvaluation.unknown => Icons.edit_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final (:color, :soft) = tone(type);
    return _Tile(
      size: size,
      color: quiet ? soft : color,
      child: Icon(
        icon(type),
        size: size * AppDimensions.crsTileIconPart,
        color: quiet ? color : AppColors.textOnDark,
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final double size;
  final Color color;
  final Widget child;

  const _Tile({required this.size, required this.color, required this.child});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(
          size * AppDimensions.crsTileRadiusPart,
        ),
        boxShadow: AppElevation.shadowCard,
      ),
      child: child,
    ),
  );
}
