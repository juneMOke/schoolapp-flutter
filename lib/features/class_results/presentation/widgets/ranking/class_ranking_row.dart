import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/ranking/class_ranking_cells.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/ranking/class_ranking_layout.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_rate_tone.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un élève du classement (R8). Toute la ligne ouvre sa fiche.
class ClassRankingRow extends StatefulWidget {
  final ClassResultsStudent student;
  final ClassResults results;
  final ClassRankingLayout layout;
  final VoidCallback onOpen;

  const ClassRankingRow({
    super.key,
    required this.student,
    required this.results,
    required this.layout,
    required this.onOpen,
  });

  @override
  State<ClassRankingRow> createState() => _ClassRankingRowState();
}

class _ClassRankingRowState extends State<ClassRankingRow> {
  bool _hover = false;
  bool _focus = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = widget.student;
    final header = widget.results.entete;
    final under = !s.nonClasse && (s.pourcentage ?? 100) < header.seuil;
    final tone = resultsRateTone(s.pourcentage, header.seuil);
    return Semantics(
      button: true,
      excludeSemantics: true,
      onTap: widget.onOpen,
      label: s.nonClasse || s.place == null
          ? l10n.rcvRowUnranked(s.identite.fullName)
          : l10n.rcvRowRanked(
              s.identite.fullName,
              s.place!,
              header.elevesClasses,
              ResultsFormat.rate(s.pourcentage, header.seuil),
            ),
      child: Material(
        color: _hover
            ? AppColors.rdHeadOpen
            : under
            ? AppColors.rcvUnderWash
            : AppColors.surfaceRaised,
        child: InkWell(
          onTap: widget.onOpen,
          onHover: (v) => setState(() => _hover = v),
          onFocusChange: (v) => setState(() => _focus = v),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: _focus
                  ? Border.all(
                      color: AppColors.orDoux,
                      width: AppDimensions.motionFocusRing,
                    )
                  : const Border(
                      bottom: BorderSide(color: AppColors.rdRowLine),
                    ),
            ),
            child: Stack(
              children: [
                if (_hover)
                  PositionedDirectional(
                    start: 0,
                    top: 0,
                    bottom: 0,
                    width: AppDimensions.rdRowEdge,
                    child: ColoredBox(color: tone),
                  ),
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppDimensions.rdRankRow,
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: widget.layout.wide
                          ? AppSpacing.lg
                          : AppSpacing.md,
                      vertical: AppSpacing.tight,
                    ),
                    child: ClassRankingCells(
                      student: s,
                      results: widget.results,
                      layout: widget.layout,
                      hovered: _hover,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
