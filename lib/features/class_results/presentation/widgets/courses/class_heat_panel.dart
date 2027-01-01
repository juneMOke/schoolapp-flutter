import 'package:school_app_flutter/features/class_results/presentation/widgets/courses/class_heat_names.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/courses/class_heat_grid.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_frame.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La carte de chaleur élèves × cours (R13). La colonne des noms reste en
/// place quand les cours défilent ; un nom ouvre la fiche, une case touchée
/// se lit en bulle (Q15).
class ClassHeatPanel extends StatefulWidget {
  final ClassResults results;
  final ValueChanged<String> onStudent;

  const ClassHeatPanel({
    super.key,
    required this.results,
    required this.onStudent,
  });

  @override
  State<ClassHeatPanel> createState() => _ClassHeatPanelState();
}

class _ClassHeatPanelState extends State<ClassHeatPanel> {
  /// La case survolée (ligne, colonne) : ses bandes seules se redessinent.
  final _hover = ValueNotifier<(int, int)?>(null);

  @override
  void dispose() {
    _hover.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final results = widget.results;
    final rows = results.classes;
    final courses = results.cours;
    final seuil = results.entete.seuil;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final rowHeight =
        pointerTarget(context, AppDimensions.rcvHeatRow) *
        (scale > 1 ? scale : 1);
    final headHeight = AppDimensions.rcvHead * scale;
    final touch =
        pointerTarget(context, AppDimensions.rcvHeatRow) !=
        AppDimensions.rcvHeatRow;
    return ResultsBoardCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: ResultsBoardCard.innerRadius,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                ResultsHeroFrame.isNarrow(context)
                    ? AppSpacing.md
                    : AppDimensions.rdPanelPad - 2,
                AppDimensions.rdTilePad,
                AppSpacing.md,
                0,
              ),
              child: ResultsBoardHead(
                large: true,
                icon: Icons.grid_view_outlined,
                ink: AppColors.terreCuite,
                soft: AppColors.rdAlertClay,
                title: l10n.rcvHeatTitle,
                subtitle: touch
                    ? l10n.rcvHeatTextTouch(seuil)
                    : l10n.rcvHeatText(seuil),
              ),
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                final names =
                    (constraints.maxWidth >= AppBreakpoints.classCourseRowMin
                        ? AppDimensions.rcvHeatName
                        : AppDimensions.rcvHeatNameCompact) *
                    scale;
                final minimum = AppDimensions.rcvHeatColumn * scale;
                final room = constraints.maxWidth - names;
                final count = courses.length + 1;
                // Une place pour chacun, sinon les cours défilent.
                final column = room / count > minimum ? room / count : minimum;
                // Les noms prennent une part de la place en trop.
                final spare = column > minimum * 1.35
                    ? (column - minimum * 1.35) * count
                    : 0.0;
                final nameWidth = (names + spare).roundToDouble();
                final grid = ClassHeatGrid(
                  results: results,
                  rows: rows,
                  hover: _hover,
                  column: spare > 0 ? minimum * 1.35 : column,
                  rowHeight: rowHeight,
                  headHeight: headHeight,
                );
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: nameWidth,
                      child: ClassHeatNames(
                        rows: rows,
                        hover: _hover,
                        rowHeight: rowHeight,
                        headHeight: headHeight,
                        short:
                            constraints.maxWidth <
                            AppBreakpoints.classCourseRowMin,
                        onStudent: widget.onStudent,
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: grid,
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
