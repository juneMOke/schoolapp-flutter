import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/palmares_grid_cells.dart';

/// La largeur de chaque branche : un mot (« Mathématiques », ou
/// « DÉVELOPPEMENT » au-dessus d'une seule branche) ne se coupe jamais.
abstract final class PalmaresGradeWidths {
  static Map<String, double> of(
    BuildContext context,
    Palmares palmares,
    PalmaresCellMode mode,
  ) {
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final base = scaler.scale(
      mode == PalmaresCellMode.notes
          ? AppDimensions.palmaresGridBranch
          : AppDimensions.rpvGridBranch,
    );
    double longest(String text, TextStyle style) {
      var width = 0.0;
      for (final word in text.split(RegExp(r'\s+'))) {
        final painter = TextPainter(
          text: TextSpan(text: word, style: style),
          textDirection: direction,
          textScaler: scaler,
        )..layout();
        width = math.max(width, painter.width);
        painter.dispose();
      }
      return width + AppDimensions.rdFriseGap;
    }

    return {
      for (final part in palmares.parties)
        for (final b in part.branches)
          b.ligneId: [
            base,
            longest(b.libelle, PalmaresHeaderLabel.titleStyle),
            if (part.branches.length == 1)
              longest(part.libelle.toUpperCase(), PalmaresPartLabel.style),
          ].reduce(math.max),
    };
  }
}
