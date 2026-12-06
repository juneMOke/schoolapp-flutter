import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';

/// La mise en page de la saisie par cours, mesurée sur la largeur reçue :
/// branches, fiche et chiffres côte à côte ; puis les chiffres sous la fiche ;
/// enfin, sur un écran étroit, un sélecteur de branche au-dessus.
class CoteCourseLayout extends StatelessWidget {
  final Widget unitsBar;
  final Widget rail;
  final Widget select;
  final Widget sheet;
  final Widget stats;

  const CoteCourseLayout({
    super.key,
    required this.unitsBar,
    required this.rail,
    required this.select,
    required this.sheet,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      const gap = SizedBox(width: AppSpacing.md);
      const vgap = SizedBox(height: AppSpacing.md);
      final Widget body;
      if (width >= AppBreakpoints.coteCourseThreeColMin) {
        body = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: AppDimensions.coteCourseRail, child: rail),
            gap,
            Expanded(child: sheet),
            gap,
            SizedBox(width: AppDimensions.coteCourseStats, child: stats),
          ],
        );
      } else if (width >= AppBreakpoints.coteCourseRailMin) {
        body = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: AppDimensions.coteCourseRail, child: rail),
            gap,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [sheet, vgap, stats],
              ),
            ),
          ],
        );
      } else {
        body = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [select, vgap, sheet, vgap, stats],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [unitsBar, vgap, body],
      );
    },
  );
}
