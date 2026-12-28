import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_blocks.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dashboard.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_labels.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/overview/fin_dash_rhythm_card.dart';
import 'package:school_app_flutter/core/components/dashboard/dashboard_two_up.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc C : un graphique par caisse, côte à côte en large.
class FinDashRhythmPanel extends StatelessWidget {
  final FinDashboard dashboard;
  final double width;
  final void Function(String currency, FinRhythmPoint point) onBar;

  const FinDashRhythmPanel({
    super.key,
    required this.dashboard,
    required this.width,
    required this.onBar,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final window = FinDashLabels.window(dashboard, l10n);
    return ResultsPanel(
      icon: Icons.trending_up_rounded,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.finDashUsdWash,
      title: l10n.finDashRhythmTitle,
      subtitle: dashboard.step == FinRhythmStep.week
          ? l10n.finDashRhythmSubtitleWeek(window)
          : l10n.finDashRhythmSubtitleDay(window),
      child: DashboardTwoUp(
        width: width,
        children: [
          for (final c in const ['USD', 'CDF'])
            FinDashRhythmCard(
              dashboard: dashboard,
              currency: c,
              width: width >= AppBreakpoints.sideBySideMin ? width / 2 : width,
              onBar: (p) => onBar(c, p),
            ),
        ],
      ),
    );
  }
}
