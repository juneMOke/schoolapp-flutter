import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_labels.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_presence_source.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/fiche/hr_presence_fiche_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/common/hr_presence_tablet_note.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/states/hr_presence_results_error_state.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/agent_window_arrivals.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/agent_window_calendar.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/agent_window_incidents.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/agent_window_pay.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/agent_window_year.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le corps : le mois (jours, heures, incidents, paie) ou l'année, et leurs
/// états — lecture, vacances, erreur, agent inconnu, école sans année.
class AgentWindowBody extends StatelessWidget {
  final HrPresenceFicheState state;
  final ValueChanged<String> onJustify;

  const AgentWindowBody({
    super.key,
    required this.state,
    required this.onJustify,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<HrPresenceFicheCubit>();
    switch (state.status) {
      case HrPresenceFicheStatus.loading:
        return EteeloListSkeleton(
          rowCount: 4,
          showAvatar: false,
          semanticsLabel: l10n.hrPresFileLoading,
        );
      case HrPresenceFicheStatus.failure:
        if (state.failure is NotFoundFailure) {
          return _empty(
            title: l10n.hrAgentNotFoundTitle,
            message: l10n.hrPresenceAgentNotFoundMessage,
            icon: Icons.person_search_outlined,
          );
        }
        return HrPresenceResultsErrorState(
          failure: state.failure,
          onRetry: () => unawaited(cubit.retry()),
        );
      case HrPresenceFicheStatus.ready:
    }
    final source = state.monthData?.source ?? state.yearData?.source;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        if (source == HrPresenceSource.tablet) const HrPresenceTabletNote(),
        ..._content(context, l10n),
      ],
    );
  }

  List<Widget> _content(BuildContext context, AppLocalizations l10n) {
    if (state.yearly) {
      final year = state.yearData;
      if (year?.schoolYear == null) {
        return [
          _empty(
            title: l10n.hrPresenceNoYearTitle,
            message: l10n.hrPresenceNoYearMessage,
            icon: Icons.event_busy_outlined,
          ),
        ];
      }
      return [AgentWindowYear(year: year!)];
    }
    final month = state.monthData;
    if (month == null) return const [];
    if (state.isHoliday) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
          child: Text(
            l10n.hrPresFileHoliday(
              PresenceLabels.month(
                MaterialLocalizations.of(context),
                state.month,
              ),
            ),
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ];
    }
    return [
      _MonthPair(
        calendar: AgentWindowCalendar(month: month, today: state.today),
        arrivals: AgentWindowArrivals(month: month, schedule: state.schedule),
      ),
      AgentWindowIncidents(
        incidents: month.incidents,
        closed: state.local?.monthClosed ?? false,
        onJustify: onJustify,
      ),
      if (month.payEffect case final pay?)
        AgentWindowPay(effect: pay, month: month.month),
    ];
  }

  Widget _empty({
    required String title,
    required String message,
    required IconData icon,
  }) => EteeloEmptyResult(
    label: title,
    description: message,
    medallionIcon: icon,
    fullWidthCard: true,
    minHeight: 0,
  );
}

/// Le calendrier et la courbe côte à côte, ou l'un sous l'autre à l'étroit.
class _MonthPair extends StatelessWidget {
  final Widget calendar;
  final Widget arrivals;

  const _MonthPair({required this.calendar, required this.arrivals});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      if (box.maxWidth < AppDimensions.hrPresFileCardsMin) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [calendar, arrivals],
        );
      }
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            Expanded(flex: 13, child: calendar),
            Expanded(flex: 15, child: arrivals),
          ],
        ),
      );
    },
  );
}
