import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';

/// Ce que la largeur permet : toutes les colonnes au bureau, sans courbe ni
/// barre sur tablette, une ligne compacte au téléphone.
class ClassRankingLayout {
  final bool wide;
  final bool full;
  final List<ClassResultsColumn> columns;

  /// Les largeurs fixes suivent la taille du texte.
  final double scale;

  const ClassRankingLayout({
    required this.wide,
    required this.full,
    required this.columns,
    required this.scale,
  });

  factory ClassRankingLayout.of(
    BuildContext context,
    double width,
    List<ClassResultsColumn> columns,
  ) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    // Une étape à nombreuses colonnes (l'année) demande plus de place.
    final extra =
        (columns.length - 3).clamp(0, 9) * AppDimensions.rcvScore * scale;
    final wide = width >= AppBreakpoints.classRankingScoresMin * scale + extra;
    return ClassRankingLayout(
      wide: wide,
      full: width >= AppBreakpoints.classRankingFullMin * scale + extra,
      columns: columns,
      scale: scale,
    );
  }

  double sized(double width) => width * scale;
}
