import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/core/components/results/results_figure_grid.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_sheet.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/sheet/class_results_course_detail.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/sheet/class_results_progress_chart.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/sheet/class_results_strengths.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les chiffres de l'élève, sa progression, ses points forts et à
/// renforcer, le détail par cours (spec §4.5). Disposition §4.1 : une
/// colonne au téléphone ; dès 1240 la progression à gauche, points forts et
/// à renforcer empilés à droite.
class ClassResultsSheetBody extends StatelessWidget {
  final ClassResultsSheet sheet;
  final ClassResults results;
  final Object? replayKey;

  const ClassResultsSheetBody({
    super.key,
    required this.sheet,
    required this.results,
    this.replayKey,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final student = sheet.eleve;
    final header = sheet.entete;
    final seuil = header.seuil;
    final evolution = student.evolution;
    final versus = header.comparaison?.code;
    String pts(double? v) => v == null ? '—' : ResultsFormat.delta(l10n, v);
    final figures = ResultsFigureGrid(
      figures: [
        ResultsFigure(
          showGauge: false,
          label: l10n.rclSheetAverage(header.cibleLibelle),
          value: student.pourcentage,
          unit: '%',
          format: (v) => ClassResultsFormat.tenth(l10n, v, seuil: seuil),
          color: ResultsFormat.tone(student.pourcentage, seuil),
          gauge: student.pourcentage,
          note: header.provisoire
              ? l10n.rclAverageProvisional
              : l10n.rclAverageFinal,
        ),
        ResultsFigure(
          showGauge: false,
          label: l10n.rclSheetPlace,
          value: student.place?.toDouble(),
          unit: l10n.rclFigureOutOf(student.classes),
          color: AppColors.bleuProfond,
          note: _join([
            if (student.exAequo) l10n.rclExAequo,
            if (evolution?.deltaPlaces == 0) l10n.rclSameRank,
          ]),
        ),
        ResultsFigure(
          showGauge: false,
          label: l10n.rclSheetGap,
          value: student.ecartClasse,
          unit: '',
          format: (v) => pts(v),
          color: (student.ecartClasse ?? 0) < 0
              ? AppColors.rtbDownInk
              : AppColors.rtbUpInk,
          note: header.moyenne == null
              ? null
              : l10n.rclSheetClassAverage(
                  ClassResultsFormat.tenth(l10n, header.moyenne, seuil: seuil),
                ),
        ),
        ResultsFigure(
          showGauge: false,
          label: l10n.rclSheetEvolutionFigure,
          value: evolution?.deltaPts,
          unit: '',
          format: (v) => pts(v),
          color: (evolution?.deltaPts ?? 0) < 0
              ? AppColors.rtbDownInk
              : AppColors.rtbUpInk,
          note: versus == null || evolution?.deltaPts == null
              ? l10n.rclSheetFirstStep
              : l10n.rclSheetVersus(versus),
        ),
      ],
    );
    final progress = ClassResultsProgressChart(
      sheet: sheet,
      frise: results.frise,
      replayKey: replayKey,
    );
    final strengths = ClassResultsStrengths(sheet: sheet, strong: true);
    final weaknesses = ClassResultsStrengths(sheet: sheet, strong: false);
    const gap = SizedBox(
      height: AppDimensions.spacingM,
      width: AppDimensions.spacingM,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final Widget middle;
        if (width >= AppBreakpoints.classResultsSheetWideMin) {
          middle = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 3, child: progress),
              gap,
              Expanded(
                flex: 2,
                child: Column(children: [strengths, gap, weaknesses]),
              ),
            ],
          );
        } else if (width >= AppBreakpoints.classResultsCardsMax) {
          middle = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              progress,
              gap,
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: strengths),
                  gap,
                  Expanded(child: weaknesses),
                ],
              ),
            ],
          );
        } else {
          middle = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [progress, gap, strengths, gap, weaknesses],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EteeloEntrance(index: 1, child: figures),
            gap,
            EteeloEntrance(index: 2, child: middle),
            gap,
            EteeloEntrance(
              index: 3,
              child: ClassResultsCourseDetail(sheet: sheet, results: results),
            ),
          ],
        );
      },
    );
  }
}

String? _join(List<String> parts) => parts.isEmpty ? null : parts.join(' · ');
