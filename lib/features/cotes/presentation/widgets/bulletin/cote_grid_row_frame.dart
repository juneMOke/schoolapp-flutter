import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_grid_layout.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_grid_context.dart';

/// L'entrée d'une ligne : celles qu'un dépliage révèle se posent au lieu
/// d'apparaître. La clé suit le contenu : replier une branche ne remonte pas
/// les lignes voisines, ni la cellule qui a le focus.
Widget coteRowReveal(CoteGridRow row, Widget child) => EteeloEntrance(
  key: ValueKey(row.id),
  index: 0,
  offsetY: AppDimensions.coteRowRevealOffset,
  duration: AppMotion.standard,
  child: child,
);

/// Le fond d'un cours dans une zone. Le survol vaut pour la ligne entière, à
/// travers les trois zones : [child] ne se reconstruit pas pour autant.
class CoteCourseRowFrame extends StatelessWidget {
  final CoteCourseRow row;
  final CoteGridContext grid;
  final EdgeInsets? padding;
  final Alignment? alignment;

  /// Le filet de la zone, sur la hauteur de la ligne.
  final Border? edge;
  final Widget child;

  const CoteCourseRowFrame({
    super.key,
    required this.row,
    required this.grid,
    required this.child,
    this.padding,
    this.alignment,
    this.edge,
  });

  @override
  Widget build(BuildContext context) {
    final id = row.cours.coursId;
    final heights = grid.heights;
    return MouseRegion(
      onEnter: (_) => grid.hoveredCours.value = id,
      onExit: (_) {
        if (grid.hoveredCours.value == id) grid.hoveredCours.value = null;
      },
      child: ValueListenableBuilder<String?>(
        valueListenable: grid.hoveredCours,
        // La zone s'arrête avant le blanc qui ferme la rubrique : ses filets
        // aussi.
        child: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            height: heights.courseHead - AppDimensions.coteRule,
            child: Container(
              padding: padding,
              alignment: alignment,
              decoration: edge == null ? null : BoxDecoration(border: edge),
              child: child,
            ),
          ),
        ),
        builder: (context, hovered, child) => AnimatedContainer(
          duration: AppMotion.micro,
          height: heights.of(row),
          decoration: BoxDecoration(
            color: hovered == id ? row.tone.wash : AppColors.surfaceRaised,
            border: row.last
                ? null
                : const Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: child,
        ),
      ),
    );
  }
}
