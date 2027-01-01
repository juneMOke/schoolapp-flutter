import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/app_bars/module_top_bar.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/layout/shell_chrome.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/dashboard/payroll_dashboard_agents_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/dashboard/payroll_dashboard_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_dashboard_links.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_dashboard_banner.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_dashboard_content.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_dashboard_location.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_dashboard_skeleton.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/states/payroll_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// RH · Paie ▸ Tableau de bord v2 : ce que la paie devait coûter, ce qu'elle
/// coûte, ce qui est versé et ce que l'école doit encore. Tout vient du
/// serveur, sur une seule requête que le PDF reprend (règle n° 14) ; hors
/// ligne, sa dernière réponse, datée. La tablette n'ajoute que le détail d'un
/// bulletin.
class PayrollDashboardPage extends StatelessWidget {
  const PayrollDashboardPage({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider<PayrollDashboardCubit>(
        create: (_) => getIt<PayrollDashboardCubit>()..load(),
      ),
      BlocProvider<PayrollDashboardAgentsCubit>(
        create: (_) => getIt<PayrollDashboardAgentsCubit>()..load(),
      ),
    ],
    child: const PayrollDashboardLocation(child: PayrollDashboardScreen()),
  );
}

class PayrollDashboardScreen extends StatelessWidget {
  const PayrollDashboardScreen({super.key});

  Future<void> _refresh(BuildContext context) => Future.wait([
    context.read<PayrollDashboardCubit>().refresh(),
    context.read<PayrollDashboardAgentsCubit>().load(),
  ]);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PageActionShortcut(
      action: PageAction.refresh,
      onInvoke: () => unawaited(_refresh(context)),
      child: DashboardMotionScope(
        motion: DashboardMotion.v21,
        child: AppPageBackground(
          width: PageContentWidth.wide,
          scrollable: true,
          // Dans la coquille, sa barre d'en-tête nomme déjà l'écran.
          appBar: ShellChrome.wraps(context)
              ? null
              : ModuleTopBar(
                  eyebrow: l10n.payrollTbEyebrow,
                  title: l10n.subMenuDashboard,
                ),
          child: BlocConsumer<PayrollDashboardCubit, PayrollDashboardState>(
            listenWhen: (previous, current) =>
                current.refreshFailureSeq != previous.refreshFailureSeq,
            listener: (context, state) => state.refreshFailure is NetworkFailure
                ? AppSnackBar.showWarning(
                    context,
                    l10n.payrollDashRefreshOffline,
                  )
                : AppSnackBar.showError(context, l10n.payrollDashRefreshFailed),
            buildWhen: (previous, current) =>
                previous.copyWith(
                  refreshFailure: () => current.refreshFailure,
                  refreshFailureSeq: current.refreshFailureSeq,
                ) !=
                current,
            builder: (context, state) => _screen(context, state),
          ),
        ),
      ),
    );
  }

  Widget _screen(BuildContext context, PayrollDashboardState state) {
    final staffFileEmpty = context
        .watch<PayrollDashboardAgentsCubit>()
        .state
        .isStaffFileEmpty;
    final dashboard = state.dashboard;
    final section = state.section;
    final ready = state.load == PayrollDashboardLoad.ready;
    final nothing =
        dashboard == null ||
        section == null ||
        dashboard.isEmpty ||
        (staffFileEmpty && !dashboard.isValidated);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, box) => PayrollDashboardBanner(
            state: state,
            width: box.maxWidth,
            figures: ready && !nothing,
            onOpenPayroll: () => PayrollDashboardLinks.go(
              context,
              PayrollDashboardLinks.payments(state.month),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        switch (state.load) {
          PayrollDashboardLoad.loading => const PayrollDashboardSkeleton(),
          PayrollDashboardLoad.failure => PayrollResultsErrorState(
            failure: state.failure,
            onRetry: () => unawaited(_refresh(context)),
          ),
          PayrollDashboardLoad.ready when nothing => _empty(
            context,
            state,
            staffFileEmpty: staffFileEmpty,
          ),
          PayrollDashboardLoad.ready => PayrollDashboardContent(
            state: state,
            dashboard: dashboard!,
            section: section!,
          ),
        },
      ],
    );
  }

  Widget _empty(
    BuildContext context,
    PayrollDashboardState state, {
    required bool staffFileEmpty,
  }) {
    final l10n = AppLocalizations.of(context)!;
    if (staffFileEmpty) {
      return EteeloEmptyResult(
        label: l10n.payrollTbNoAgent,
        description: l10n.payrollTbNoAgentHint,
        medallionIcon: Icons.groups_outlined,
        fullWidthCard: true,
        primaryAction: EteeloButton.primary(
          label: l10n.payrollTbOpenStaffFile,
          icon: Icons.work_outline_rounded,
          fullWidth: false,
          onPressed: () => PayrollDashboardLinks.go(
            context,
            PayrollDashboardLinks.staffFile(),
          ),
        ),
      );
    }
    return EteeloEmptyResult(
      label: l10n.payrollDashNoPayroll,
      description: state.isCurrentMonth ? null : l10n.payrollTbNoPayrollHint,
      medallionIcon: Icons.event_busy_outlined,
      fullWidthCard: true,
      primaryAction: state.isCurrentMonth
          ? EteeloButton.secondary(
              label: l10n.payrollDashPrepare,
              fullWidth: false,
              onPressed: () => PayrollDashboardLinks.go(
                context,
                PayrollDashboardLinks.payments(state.month),
              ),
            )
          : EteeloButton.secondary(
              label: l10n.payrollDashCurrentMonth,
              fullWidth: false,
              onPressed: () => unawaited(
                context.read<PayrollDashboardCubit>().showMonth(null),
              ),
            ),
    );
  }
}
