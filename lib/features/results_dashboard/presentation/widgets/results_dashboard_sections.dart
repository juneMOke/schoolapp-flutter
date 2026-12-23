import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_blocks.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/sections/results_detail_section.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/sections/results_evolution_chart.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/sections/results_histogram.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/sections/results_key_figures_band.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/sections/results_podium.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/sections/results_watch_list.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les sections sous le bandeau (spec §4.2-4.7), dans l'ordre de la
/// maquette ; chacune entre à son rang.
class ResultsDashboardSections extends StatelessWidget {
  final ResultsDashboard dashboard;
  final ValueChanged<ResultsQuestion> onAsk;
  final void Function(ResultsStudentFilter filter, String title) onStudents;
  final VoidCallback? onPalmares;
  final VoidCallback? onClosure;

  const ResultsDashboardSections({
    super.key,
    required this.dashboard,
    required this.onAsk,
    required this.onStudents,
    required this.onPalmares,
    this.onClosure,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final header = dashboard.entete;
    final question = header.question;
    final evolution = dashboard.evolution;
    final detail = dashboard.detail;
    final selectedCodes = _selectedCodes();
    final detailTitle = switch (detail.kind) {
      ResultsDetailKind.level => l10n.rtbDetailByLevel,
      ResultsDetailKind.classroom => l10n.rtbDetailByClass,
      ResultsDetailKind.course => l10n.rtbDetailByCourse,
    };
    const gap = SizedBox(height: AppDimensions.spacingM);

    final evolutionPanel = ResultsPanel(
      icon: Icons.trending_up,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.surfaceAlt,
      title: l10n.rtbEvolutionTitle,
      subtitle: l10n.rtbEvolutionSubtitle,
      child: evolution.unePeriodeSeulement || evolution.drawn.isEmpty
          ? Text(l10n.rtbEvolutionSingle)
          : ResultsEvolutionChart(
              series: evolution.drawn,
              seuil: header.seuil,
              selectedCodes: selectedCodes,
            ),
    );
    final detailPanel = ResultsPanel(
      icon: Icons.school_outlined,
      tone: AppColors.vertSavane,
      toneSoft: AppColors.rtbClosedSoft,
      title: detailTitle,
      subtitle: detail.kind == ResultsDetailKind.course
          ? l10n.rtbDetailCourseSubtitle(header.cibleLibelle)
          : l10n.rtbDetailDrillSubtitle,
      child: detail.isEmpty
          ? Text(l10n.rtbDetailEmpty)
          : ResultsDetailSection(
              detail: detail,
              seuil: header.seuil,
              onDrill: (line) {
                final scope = detail.kind.drillScope;
                if (scope != null) onAsk(question.withScope(scope, line.id));
              },
            ),
    );
    final histogramPanel = ResultsPanel(
      icon: Icons.bar_chart,
      tone: AppColors.rtbPlum,
      toneSoft: AppColors.rtbPlumSoft,
      title: l10n.rtbDistributionTitle,
      subtitle: l10n.rtbDistributionSubtitle(header.elevesClasses),
      child: ResultsHistogram(
        buckets: dashboard.repartition,
        seuil: header.seuil,
        onPick: (b) => onStudents(
          ResultsStudentFilter.bucket(b.tranche),
          l10n.rtbStudentsBucketTitle(b.tranche, header.scopeLibelle),
        ),
      ),
    );
    final bestPanel = ResultsPanel(
      icon: Icons.emoji_events_outlined,
      tone: AppColors.terreCuite,
      toneSoft: AppColors.rtbBronzeFrom,
      title: l10n.rtbBestTitle(header.scopeLibelle),
      subtitle: header.provisoire
          ? l10n.rtbBestSubtitleProvisional(header.cibleLibelle)
          : l10n.rtbBestSubtitleFinal(header.cibleLibelle),
      action: onPalmares == null
          ? null
          : EteeloButton.secondary(
              label: l10n.rtbBestFullRanking,
              icon: Icons.emoji_events_outlined,
              fullWidth: false,
              onPressed: onPalmares,
            ),
      child: ResultsPodium(
        students: dashboard.meilleurs,
        showClass: header.scope != ResultsScope.classroom,
        seuil: header.seuil,
      ),
    );
    final watchPanel = ResultsPanel(
      icon: Icons.warning_amber_rounded,
      tone: AppColors.rtbDownInk,
      toneSoft: AppColors.rtbDownSoft,
      title: l10n.rtbWatchTitle,
      subtitle: l10n.rtbWatchSubtitle(header.scopeLibelle),
      child: ResultsWatchList(
        dashboard: dashboard,
        onStudents: (filter) => onStudents(
          filter,
          filter.isDropping
              ? l10n.rtbStudentsDroppingTitle(
                  dashboard.aSurveiller.depuis ?? '—',
                  header.scopeLibelle,
                )
              : l10n.rtbStudentsBelowTitle(header.seuil, header.scopeLibelle),
        ),
        onClosure: onClosure,
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final side =
            constraints.maxWidth >= AppBreakpoints.resultsPanelsSideBySideMin;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EteeloEntrance(
              index: 1,
              child: ResultsKeyFiguresBand(dashboard: dashboard),
            ),
            gap,
            EteeloEntrance(index: 2, child: evolutionPanel),
            gap,
            if (side)
              // Alignés en haut : IntrinsicHeight ne traverse ni les
              // LayoutBuilder ni le SegmentedButton du détail.
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: EteeloEntrance(index: 3, child: detailPanel)),
                  const SizedBox(width: AppDimensions.spacingM),
                  Expanded(
                    child: EteeloEntrance(index: 4, child: histogramPanel),
                  ),
                ],
              )
            else ...[
              EteeloEntrance(index: 3, child: detailPanel),
              gap,
              EteeloEntrance(index: 4, child: histogramPanel),
            ],
            gap,
            EteeloEntrance(index: 5, child: bestPanel),
            gap,
            EteeloEntrance(index: 6, child: watchPanel),
          ],
        );
      },
    );
  }

  /// Les codes des périodes que couvre la cible (une case, un groupe, ou
  /// l'année entière).
  Set<String> _selectedCodes() {
    final key = dashboard.entete.cibleKey;
    final single = dashboard.caseOf(key);
    if (single != null) return {single.code};
    for (final frise in dashboard.frises) {
      for (final g in frise.groupes) {
        if (g.cibleKey == key) return {for (final c in g.cases) c.code};
      }
    }
    return {for (final c in dashboard.allCases) c.code};
  }
}
