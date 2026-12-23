import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/stats/results_courses_dialog.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/stats/results_alert_tile.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_card.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_dashboard_actions.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/stats/results_scope_lists.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Alertes à prendre en compte » (R15) : quatre cartes, chacune ouvre sa
/// liste. À zéro, la carte n'a pas de lien.
class ResultsAlertsPanel extends StatelessWidget {
  final ResultsDashboard dashboard;

  const ResultsAlertsPanel({super.key, required this.dashboard});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final header = dashboard.entete;

    return ResultsBoardCard(
      large: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ResultsBoardHead(
            large: true,
            icon: Icons.warning_amber_rounded,
            ink: AppColors.rdLateInk,
            soft: AppColors.rdLateSoft,
            title: l10n.rdAlertsTitle,
            subtitle: l10n.rdAlertsSubtitle(
              header.scope == ResultsScope.school
                  ? l10n.rdWholeSchool
                  : header.scopeLibelle,
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final scale = MediaQuery.textScalerOf(context).scale(1);
              final width = constraints.maxWidth / scale;
              final compact = width < AppBreakpoints.resultsRankRowMin;
              final cards = _cards(context, l10n, compact);
              final columns = compact
                  ? 1
                  : width >= AppBreakpoints.resultsRateThreeColumnsMin
                  ? cards.length
                  : 2;
              return Column(
                children: [
                  for (var i = 0; i < cards.length; i += columns) ...[
                    if (i > 0) const SizedBox(height: AppDimensions.rdFriseGap),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var j = i; j < i + columns; j++) ...[
                            if (j > i)
                              const SizedBox(width: AppDimensions.rdFriseGap),
                            Expanded(
                              child: j < cards.length
                                  ? ResultsCascade(index: j, child: cards[j])
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  List<Widget> _cards(
    BuildContext context,
    AppLocalizations l10n,
    bool compact,
  ) {
    final header = dashboard.entete;
    final watch = dashboard.aSurveiller;
    final ranked = header.elevesClasses;
    final below = watch.sousSeuil;
    final drop = watch.enBaisse;
    final since = watch.depuis ?? dashboard.chiffresCles.comparaison?.code;
    final weak = watch.classesSousMoyenne;
    final average = ResultsFormat.whole(weak?.moyenne);
    final courses = watch.coursFaibles;
    return [
      ResultsAlertTile(
        compact: compact,
        icon: Icons.warning_amber_rounded,
        ink: AppColors.rdLateInk,
        fill: AppColors.rdAlertRed,
        line: AppColors.rdAlertRedLine,
        count: below,
        title: l10n.rdAlertBelow(header.seuil),
        text: l10n.rdAlertBelowText(
          ranked == 0 ? 0 : (100 * below / ranked).round(),
        ),
        link: l10n.rdSeeList,
        onTap: below == 0
            ? null
            : () => openResultsStudents(
                context,
                dashboard,
                filter: ResultsStudentFilter.belowThreshold,
                title: l10n.rdListBelow(header.seuil, header.scopeLibelle),
              ),
      ),
      ResultsAlertTile(
        compact: compact,
        icon: Icons.trending_down_rounded,
        ink: AppColors.rdAlmostInk,
        fill: AppColors.rdAlertOchre,
        line: AppColors.rdAlertOchreLine,
        count: drop,
        title: l10n.rdAlertDrop,
        text: drop == null || since == null
            ? l10n.rdAlertNoCompare
            : drop == 0
            ? l10n.rdAlertNobody(since)
            : l10n.rdAlertDropText(since),
        link: l10n.rdSeeList,
        onTap: drop == null || drop == 0
            ? null
            : () => openResultsStudents(
                context,
                dashboard,
                filter: ResultsStudentFilter.dropping,
                title: l10n.rdListDrop(since ?? '—', header.scopeLibelle),
              ),
      ),
      if (weak != null)
        ResultsAlertTile(
          compact: compact,
          icon: Icons.apartment_outlined,
          ink: AppColors.terreCuite,
          fill: AppColors.rdAlertClay,
          line: AppColors.rdAlertClayLine,
          count: weak.nombre,
          title: l10n.rdAlertClasses,
          text: weak.nombre == 0 || weak.plusBasse == null
              ? l10n.rdAlertClassesNone(average)
              : l10n.rdAlertClassesText(
                  average,
                  weak.plusBasse!,
                  ResultsFormat.whole(weak.plusBasseMoyenne),
                ),
          link: l10n.rdSeeList,
          onTap: weak.nombre == 0
              ? null
              : () => showWeakClasses(context, dashboard),
        ),
      ResultsAlertTile(
        compact: compact,
        icon: Icons.menu_book_outlined,
        ink: AppColors.bleuArdoise,
        fill: AppColors.rdAlertBlue,
        line: AppColors.rdAlertBlueLine,
        title: l10n.rdAlertCourses,
        // Vide à l'école et au cycle : la liste, elle, se demande à part.
        text: courses
            .take(3)
            .map((c) => '${c.libelle} ${ResultsFormat.whole(c.moyenne)} %')
            .join(' · '),
        link: l10n.rdSeeCourses,
        onTap: () => showResultsCourses(context, dashboard),
      ),
    ];
  }
}
