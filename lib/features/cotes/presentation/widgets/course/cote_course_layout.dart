import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/core/components/results/results_sticky_side.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';

/// La disposition de la fiche, prise sur la largeur de contenu.
enum CoteSheetLayout {
  /// Sous 700 : les cours en rangée, un élève à la fois ou toute la liste.
  phone,

  /// Les cours à gauche, la grille.
  grid,

  /// Grand écran : la grille gagne la colonne « Rappel ».
  gridWide,
}

/// La mise en page de la saisie par cours (§4.1).
class CoteCourseLayout extends StatelessWidget {
  final Widget list;
  final Widget strip;
  final Widget Function(CoteSheetLayout layout) sheet;

  const CoteCourseLayout({
    super.key,
    required this.list,
    required this.strip,
    required this.sheet,
  });

  static CoteSheetLayout layoutFor(double width) =>
      width < AppBreakpoints.coteCourseRailMin
      ? CoteSheetLayout.phone
      : width < AppBreakpoints.coteCourseReminderMin
      ? CoteSheetLayout.grid
      : CoteSheetLayout.gridWide;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final layout = layoutFor(constraints.maxWidth);
      if (layout == CoteSheetLayout.phone) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EteeloEntrance(index: 1, child: strip),
            const SizedBox(height: AppSpacing.md),
            EteeloEntrance(index: 2, child: sheet(layout)),
          ],
        );
      }
      return ResultsStickySide(
        top: AppSpacing.sm,
        sideWidth: AppDimensions.coteCourseRail,
        gap: AppSpacing.lg,
        side: EteeloEntrance(index: 1, child: list),
        child: EteeloEntrance(index: 2, child: sheet(layout)),
      );
    },
  );
}
