import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:school_app_flutter/core/components/states/dashboard_offline_note.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_presence_source.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/recap/hr_presence_recap_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_banner.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_closure_card.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_filters.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_gestures.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_skeleton.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_table.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_text.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/states/hr_presence_results_error_state.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/attendance/register/staff_register_empty.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le récapitulatif : le bandeau et l'équation, la clôture en quatre étapes,
/// puis les agents.
class RecapBody extends StatelessWidget {
  final HrPresenceRecapState state;

  const RecapBody({super.key, required this.state});

  @override
  Widget build(BuildContext context) => PermissionAware(
    builder: (context) => LayoutBuilder(
      builder: (context, box) => DashboardMotionScope(
        motion: DashboardMotion.v21,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.lg,
          children: [
            // Le mois pilote tout l'écran : il reste au bandeau pendant le
            // chargement et sur une erreur.
            RecapBanner(state: state, width: box.maxWidth),
            ..._content(context, box.maxWidth),
          ],
        ),
      ),
    ),
  );

  List<Widget> _content(BuildContext context, double width) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<HrPresenceRecapCubit>();
    final recap = state.recap;
    if (state.status == HrPresenceRecapStatus.failure) {
      return [
        HrPresenceResultsErrorState(
          failure: state.failure,
          onRetry: () => unawaited(cubit.retry()),
        ),
      ];
    }
    if (state.status == HrPresenceRecapStatus.loading || recap == null) {
      return [
        RecapSkeleton(
          stacked: width < AppBreakpoints.hrRecapStackedMax,
          money: RecapGestures(context).canOpenPayroll,
        ),
      ];
    }
    if (recap.staff.isEmpty && recap.classDays > 0) {
      return const [StaffRegisterEmpty()];
    }
    if (recap.classDays == 0) return [_holiday(context, l10n, cubit)];
    return [
      if (recap.source == HrPresenceSource.tablet)
        DashboardOfflineNote(
          message: l10n.hrPresTabletNote,
          icon: Icons.tablet_android_outlined,
        ),
      RecapClosureCard(state: state, closing: state.closing!),
      RecapFilters(state: state, width: width),
      if (state.visibleRows.isEmpty)
        _noMatch(l10n, cubit)
      else
        RecapTable(
          state: state,
          recap: recap,
          width: width,
          onOpen: cubit.setOpenAgent,
        ),
    ];
  }

  Widget _noMatch(AppLocalizations l10n, HrPresenceRecapCubit cubit) {
    final onlyDeducted =
        state.deductedFilter &&
        state.text.trim().isEmpty &&
        state.contract == null;
    return EteeloEmptyResult(
      label: onlyDeducted
          ? l10n.hrPresRecapNoDeducted
          : l10n.hrPresRecapNoAgent,
      medallionIcon: onlyDeducted ? Icons.check : Icons.search_rounded,
      minHeight: 0,
      fullWidthCard: true,
      primaryAction: EteeloButton.secondary(
        label: l10n.hrPresRegShowAll,
        onPressed: cubit.clearFilters,
        fullWidth: false,
      ),
    );
  }

  Widget _holiday(
    BuildContext context,
    AppLocalizations l10n,
    HrPresenceRecapCubit cubit,
  ) => EteeloEmptyResult(
    label: l10n.hrPresRecapHolidayTitle(RecapText.month(context, state.month)),
    description: l10n.hrPresRecapHolidayBody,
    medallionIcon: Icons.beach_access_outlined,
    minHeight: 0,
    fullWidthCard: true,
    primaryAction: state.isCurrentMonth
        ? null
        : EteeloButton.secondary(
            label: l10n.hrPresRecapHolidayBack,
            onPressed: () => unawaited(cubit.goCurrentMonth()),
            fullWidth: false,
          ),
  );
}
