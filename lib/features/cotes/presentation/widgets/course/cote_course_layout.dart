import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_sheet.dart';

/// La mise en page de la saisie par cours, sur la largeur de contenu
/// (§4.1) : sous 700, la liste déroulante des cours au-dessus de cartes ; de
/// 700 à 1240, Cours · Saisie avec le ruban collant ; au-delà, une troisième
/// colonne « En direct ». Les panneaux arrivent l'un après l'autre.
class CoteCourseLayout extends StatelessWidget {
  final Widget list;
  final Widget picker;
  final Widget Function(CoteSheetLayout layout) sheet;
  final Widget live;

  const CoteCourseLayout({
    super.key,
    required this.list,
    required this.picker,
    required this.sheet,
    required this.live,
  });

  /// La disposition de la fiche pour [width].
  static CoteSheetLayout layoutFor(double width) {
    if (width < AppBreakpoints.coteCourseRailMin) return CoteSheetLayout.cards;
    if (width >= AppBreakpoints.coteCourseThreeColMin) {
      return CoteSheetLayout.gridLive;
    }
    return width < AppBreakpoints.coteCourseBarMin
        ? CoteSheetLayout.gridNarrow
        : CoteSheetLayout.grid;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final layout = layoutFor(constraints.maxWidth);
      const gap = SizedBox(width: AppSpacing.md);
      Widget enter(int index, Widget child) =>
          EteeloEntrance(index: index, child: child);
      switch (layout) {
        case CoteSheetLayout.cards:
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              enter(1, picker),
              const SizedBox(height: AppSpacing.md),
              enter(2, sheet(layout)),
            ],
          );
        case CoteSheetLayout.gridLive:
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: AppDimensions.coteCourseRail,
                child: enter(1, list),
              ),
              gap,
              Expanded(child: enter(2, sheet(layout))),
              gap,
              SizedBox(
                width: AppDimensions.coteCourseStats,
                child: enter(3, live),
              ),
            ],
          );
        case CoteSheetLayout.grid:
        case CoteSheetLayout.gridNarrow:
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: AppDimensions.coteCourseRail,
                child: enter(1, list),
              ),
              gap,
              Expanded(child: enter(2, sheet(layout))),
            ],
          );
      }
    },
  );
}
