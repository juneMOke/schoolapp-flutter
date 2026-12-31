import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/components/app_bars/module_top_bar.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/layout/shell_chrome.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/config/payroll_config_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_state.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_editor.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/payroll_notices.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/states/payroll_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// RH · Paie ▸ Configuration v2 — le barème de l'école et ses règles de
/// règlement. La direction le modifie (`hr.pay.manage`), en ligne ; l'économe
/// le consulte. Une paie validée garde le sien.
class PayrollSettingsPage extends StatelessWidget {
  const PayrollSettingsPage({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider<PayrollCubit>(create: (_) => getIt<PayrollCubit>()..load()),
      BlocProvider<PayrollConfigCubit>(
        create: (_) => getIt<PayrollConfigCubit>()..loadHistory(),
      ),
    ],
    child: const PayrollConfigRefresh(child: PayrollSettingsScreen()),
  );
}

/// F5 : les flux de la paie, puis le socle — il porte le barème — et
/// l'historique. Une saisie en cours reste.
class PayrollConfigRefresh extends StatelessWidget {
  final Widget child;

  const PayrollConfigRefresh({super.key, required this.child});

  Future<void> _refresh(BuildContext context) async {
    final payroll = context.read<PayrollCubit>();
    await Future.wait([
      payroll.syncAndRefresh(),
      context.read<PayrollConfigCubit>().refresh(),
    ]);
    if (!payroll.isClosed) await payroll.refresh();
  }

  @override
  Widget build(BuildContext context) => PageActionShortcut(
    action: PageAction.refresh,
    onInvoke: () => unawaited(_refresh(context)),
    child: child,
  );
}

class PayrollSettingsScreen extends StatelessWidget {
  const PayrollSettingsScreen({super.key});

  /// Dans la coquille, sa barre d'en-tête nomme déjà l'écran.
  static PreferredSizeWidget? topBar(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ShellChrome.wraps(context)
        ? null
        : ModuleTopBar(
            eyebrow: l10n.payrollTbEyebrow,
            title: l10n.payrollCfgTitle,
          );
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<PayrollCubit, PayrollState>(
        listenWhen: (previous, current) =>
            current.notice != null && previous.notice != current.notice,
        listener: (context, state) => showPayrollNotice(
          context,
          state.notice!,
          monthLabel: PayrollLabels.month(context, state.month),
        ),
        buildWhen: (previous, current) =>
            previous.load != current.load ||
            previous.failure != current.failure ||
            previous.snapshot != current.snapshot,
        builder: (context, state) => switch (state.load) {
          PayrollLoad.ready => PayrollConfigEditor(
            snapshot: state.snapshot,
            month: state.currentMonth,
            readOnly: !PermissionGate.allows(
              context,
              kPayrollManageAccess.requires,
            ),
          ),
          PayrollLoad.failure => _page(
            context,
            PayrollResultsErrorState(
              failure: state.failure,
              onRetry: context.read<PayrollCubit>().load,
            ),
          ),
          PayrollLoad.loading => _page(
            context,
            Semantics(
              liveRegion: true,
              label: AppLocalizations.of(context)!.payrollCfgLoading,
              child: const EteeloListSkeleton(rowCount: 8),
            ),
          ),
        },
      );

  Widget _page(BuildContext context, Widget child) => AppPageBackground(
    width: PageContentWidth.wide,
    appBar: topBar(context),
    child: child,
  );
}
