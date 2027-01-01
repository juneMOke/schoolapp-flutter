import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';

/// La largeur du nom de cours le plus long, à l'échelle du texte : la
/// colonne des cours s'y ajuste plutôt que de couper.
double coteLongestCourse(Iterable<CoteCours> all, TextScaler scaler) {
  var longest = 0.0;
  for (final cours in all) {
    final painter = TextPainter(
      text: TextSpan(text: cours.branche, style: AppTypography.coteGridCourse),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    longest = math.max(longest, painter.width);
    painter.dispose();
  }
  return longest.ceilToDouble();
}

/// La zone centrale quand elle ne tient pas : elle défile de côté, barre
/// visible, entre les filets des colonnes figées.
class CoteScrollingCenter extends StatelessWidget {
  final ScrollController controller;
  final double width;
  final Widget child;

  const CoteScrollingCenter({
    super.key,
    required this.controller,
    required this.width,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(right: BorderSide(color: AppColors.borderStrong)),
      ),
      child: Scrollbar(
        controller: controller,
        thumbVisibility: true,
        child: SingleChildScrollView(
          controller: controller,
          scrollDirection: Axis.horizontal,
          child: SizedBox(width: width, child: child),
        ),
      ),
    );
  }
}
