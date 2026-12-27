import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_arrival.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/dashboard/hr_presence_dashboard_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/dashboard/hr_presence_today_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_context.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_labels.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/dash_actions.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/dash_banner.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/dash_body.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau et le corps du tableau de bord, sur la largeur disponible.
class DashView extends StatelessWidget {
  final HrPresenceDashboardState state;
  final bool agentsShown;
  final ValueChanged<bool> onTab;
  final DashActions actions;

  const DashView({
    super.key,
    required this.state,
    required this.agentsShown,
    required this.onTab,
    required this.actions,
  });

  /// Aujourd'hui quand la période ne dit pas quel jour compléter.
  void _openFirstHole(String? knownHole) {
    final day = state.dashboard?.firstUnscoredDay(knownHole: knownHole);
    day == null ? actions.onRegister() : actions.onRegisterDay(day);
  }

  @override
  Widget build(BuildContext context) {
    final schoolYear = context.select<AcademicYearContextBloc, String?>(
      (bloc) => bloc.state.context?.academicYear.name,
    );
    return BlocBuilder<HrPresenceTodayCubit, HrPresenceTodayState>(
      builder: (context, today) => LayoutBuilder(
        builder: (context, box) =>
            _content(context, today, box.maxWidth, schoolYear),
      ),
    );
  }

  Widget _content(
    BuildContext context,
    HrPresenceTodayState today,
    double width,
    String? schoolYear,
  ) {
    final cubit = context.read<HrPresenceDashboardCubit>();
    final window = state.window;
    final periodLabel = window == null
        ? ''
        : HrPresenceLabels.period(
            window,
            state.period,
            AppLocalizations.of(context)!,
            MaterialLocalizations.of(context),
            schoolYear: schoolYear,
          );
    final writes = PermissionGate.allowsAccess(
      context,
      kStaffAttendanceWriteAccess,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DashboardArrival(
          index: 0,
          child: DashBanner(
            state: state,
            periodLabel: periodLabel,
            width: width,
            controls: state.opened && !DashBody.isFileEmpty(state, today),
            deducted: today.overview?.payEffect?.deductionEnabled,
            agentsShown: agentsShown,
            yearStart: HrPresenceContext.yearStart(context),
            onTab: onTab,
            onPeriod: (period) => unawaited(cubit.setPeriod(period)),
            onRange: (range) => unawaited(cubit.setRange(range)),
            onMark: writes ? actions.onRegister : null,
            onUnscored: () =>
                _openFirstHole(today.overview?.todo.firstUnscoredDate),
            onRecap: actions.onRecap,
          ),
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        // Le contenu d'un onglet monte de 12 px.
        EteeloEntrance(
          key: ValueKey(agentsShown),
          index: 0,
          duration: AppMotion.tabContent,
          offsetY: AppDimensions.tabContentRise,
          curve: AppMotion.glide,
          child: DashBody(
            state: state,
            today: today,
            agentsShown: agentsShown,
            width: width,
            periodLabel: periodLabel,
            actions: actions,
          ),
        ),
      ],
    );
  }
}
