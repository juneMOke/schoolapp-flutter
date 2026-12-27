import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dashboard/dashboard_two_up.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_scroll_reveal.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_dashboard_skeletons.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/dashboard/hr_presence_today_state.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/category_card.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/dash_actions.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/dash_card.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/morning_card.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/pay_effect_band.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/todo_card.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/trend_card.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/states/hr_presence_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Aujourd'hui » : les cartes que la période ne change pas. « Ce matin »
/// vient de la tablette ; les autres de la vue d'ensemble, et chacune dit son
/// mois ou ses semaines.
class TodaySection extends StatelessWidget {
  final HrPresenceTodayState today;
  final double width;
  final DashActions actions;

  const TodaySection({
    super.key,
    required this.today,
    required this.width,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final overview = today.overview;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DashSectionTitle(AppLocalizations.of(context)!.hrPresDashSectionToday),
        const SizedBox(height: AppSpacing.lg),
        DashboardTwoUp(
          width: width,
          minWidth: AppBreakpoints.hrPresDashTwoColumnsMin,
          children: [
            EteeloScrollReveal(
              index: 0,
              child: MorningCard(today: today, onRegister: actions.onRegister),
            ),
            EteeloScrollReveal(
              index: 1,
              child: TodoCard(
                today: today,
                onRegister: (day) => day == null
                    ? actions.onRegister()
                    : actions.onRegisterDay(day),
                onAgents: (agents) =>
                    actions.onAgent(agents.first, agents, currentMonth: true),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        if (overview == null)
          today.overviewFailure == null
              ? const EteeloChartSkeleton()
              : HrPresenceResultsErrorState(
                  failure: today.overviewFailure,
                  onRetry: actions.onRetry,
                )
        else ...[
          EteeloScrollReveal(
            index: 2,
            child: PayEffectBand(
              overview: overview,
              members: today.members,
              onRecap: actions.onRecap,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          DashboardTwoUp(
            width: width,
            minWidth: AppBreakpoints.hrPresDashTwoColumnsMin,
            children: [
              EteeloScrollReveal(
                index: 3,
                child: TrendCard(overview: overview),
              ),
              EteeloScrollReveal(
                index: 4,
                child: CategoryCard(overview: overview),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
