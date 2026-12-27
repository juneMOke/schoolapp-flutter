import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_scroll_reveal.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_dashboard_skeletons.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/components/states/dashboard_offline_note.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/entities/dashboard_period.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_presence_source.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/dashboard/hr_presence_dashboard_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/dashboard/hr_presence_today_state.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/agents_panel.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/calendar_card.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/dash_actions.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/dash_card.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/days_card.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/today_section.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/states/hr_presence_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Sous le bandeau : la vue d'ensemble ou l'assiduité, et les états de
/// l'écran.
class DashBody extends StatelessWidget {
  final HrPresenceDashboardState state;
  final HrPresenceTodayState today;
  final bool agentsShown;
  final double width;

  /// « Ce mois · septembre 2026 ».
  final String periodLabel;
  final DashActions actions;

  const DashBody({
    super.key,
    required this.state,
    required this.today,
    required this.agentsShown,
    required this.width,
    required this.periodLabel,
    required this.actions,
  });

  /// Le fichier du personnel est vide : rien à pointer, ni ici ni au serveur.
  static bool isFileEmpty(
    HrPresenceDashboardState state,
    HrPresenceTodayState today,
  ) => today.fileEmpty && state.dashboard?.staffCount == 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (isFileEmpty(state, today)) {
      return EteeloEmptyResult(
        label: l10n.hrPresDashEmptyTitle,
        description: l10n.hrPresDashEmptyMessage,
        medallionIcon: Icons.groups_outlined,
        fullWidthCard: true,
        primaryAction: KubaButton(
          label: l10n.hrPresDashEmptyAction,
          icon: Icons.work_outline_rounded,
          onPressed: actions.onStaffFile,
        ),
      );
    }
    if (!state.opened) {
      return state.status == HrPresenceDashboardStatus.failure
          ? _error()
          : _skeleton(l10n);
    }
    final note = state.dashboard?.source == HrPresenceSource.tablet
        ? DashboardOfflineNote(message: l10n.hrPresDashTablet)
        : null;
    final sections = agentsShown
        ? [_period(context, l10n, list: true)]
        : [
            TodaySection(today: today, width: width, actions: actions),
            DashSectionTitle(l10n.hrPresDashSectionPeriod(periodLabel)),
            _period(context, l10n, list: false),
          ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, section) in [?note, ...sections].indexed) ...[
          if (index > 0) const SizedBox(height: AppSpacing.lg),
          section,
        ],
      ],
    );
  }

  Widget _error() => HrPresenceResultsErrorState(
    failure: state.failure,
    onRetry: actions.onRetry,
  );

  static Widget _skeleton(AppLocalizations l10n) => Semantics(
    label: l10n.hrPresDashLoading,
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EteeloChartSkeleton(),
        SizedBox(height: AppSpacing.lg),
        EteeloListSkeleton(),
      ],
    ),
  );

  /// Ce qui répond à la période : le graphique et le calendrier, ou la liste.
  Widget _period(
    BuildContext context,
    AppLocalizations l10n, {
    required bool list,
  }) {
    final dashboard = state.dashboard;
    if (state.status == HrPresenceDashboardStatus.failure) return _error();
    if (dashboard == null) {
      return Semantics(
        label: l10n.hrPresDashLoading,
        child: list ? const EteeloListSkeleton() : const EteeloChartSkeleton(),
      );
    }
    if (dashboard.staffCount == 0 || dashboard.classDays == 0) {
      // Sans jour de classe, personne n'est dû : c'est la période qu'on dit.
      final nobody = dashboard.classDays > 0;
      return EteeloEmptyResult(
        label: nobody
            ? l10n.hrPresDashEmptyTitle
            : l10n.hrPresenceNoClassDaysTitle,
        description: nobody
            ? l10n.hrPresDashNoContract
            : l10n.hrPresDashNoClass,
        medallionIcon: nobody
            ? Icons.groups_outlined
            : Icons.event_busy_outlined,
        fullWidthCard: true,
        primaryAction: nobody || state.period == DashboardPeriod.month
            ? null
            : KubaButton(
                label: l10n.dashboardPeriodMonth,
                icon: Icons.calendar_today_outlined,
                tone: KubaButtonTone.outline,
                height: AppDimensions.minTouchTarget,
                onPressed: () => unawaited(
                  context.read<HrPresenceDashboardCubit>().setPeriod(
                    DashboardPeriod.month,
                  ),
                ),
              ),
      );
    }
    if (list) {
      // Seule la liste suit la recherche.
      return BlocBuilder<HrPresenceDashboardCubit, HrPresenceDashboardState>(
        buildWhen: (previous, current) => previous.text != current.text,
        builder: (context, current) => AgentsPanel(
          state: state.copyWith(text: current.text),
          periodLabel: periodLabel,
          onAgent: (agent) => actions.onAgent(agent.staffMemberId, [
            for (final row in current.visibleStaff) row.agent.staffMemberId,
          ]),
        ),
      );
    }
    final calendar = dashboard.calendar;
    return Column(
      key: ValueKey(state.window),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EteeloScrollReveal(
          index: 0,
          child: DaysCard(dashboard: dashboard, onDay: actions.onRegisterDay),
        ),
        // Au-delà de 31 jours, les cases ne se liraient plus.
        if (calendar != null) ...[
          const SizedBox(height: AppSpacing.lg),
          EteeloScrollReveal(
            index: 1,
            child: CalendarCard(
              calendar: calendar,
              onDay: actions.onRegisterDay,
              onAgent: (agent) => actions.onAgent(agent.staffMemberId, [
                for (final row in calendar.staff) row.agent.staffMemberId,
              ]),
            ),
          ),
        ],
      ],
    );
  }
}
