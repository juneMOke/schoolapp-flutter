import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/components/refresh/page_refresh_scope.dart';
import 'package:school_app_flutter/core/components/states/dashboard_offline_note.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/core/navigation/location_query.dart';
import 'package:school_app_flutter/core/offline/network_status_cubit.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tight_text_theme.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_layout.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_links.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_notice.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_local_write.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/actions/payment_actions.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/payment_assistants.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/bloc/payroll_payments_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payments_address.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/banner/payments_banner.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/common/payment_access.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/detail/payment_detail.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/dialogs/payment_reason_popin.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/list/payments_list.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/list/payments_states.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/states/staff_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// RH · Paie ▸ Paiements : tout ce qui a été payé aux agents, et le circuit
/// d'un paiement. La lecture est locale ; décider exige le réseau.
class PayrollPaymentsPage extends StatelessWidget {
  const PayrollPaymentsPage({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => getIt<PayrollPaymentsCubit>()),
      BlocProvider(create: (_) => getIt<NetworkStatusCubit>()..start()),
    ],
    child: const TightTextTheme(child: PayrollPaymentsScreen()),
  );
}

class PayrollPaymentsScreen extends StatefulWidget {
  const PayrollPaymentsScreen({super.key});

  @override
  State<PayrollPaymentsScreen> createState() => _PayrollPaymentsScreenState();
}

class _PayrollPaymentsScreenState extends State<PayrollPaymentsScreen> {
  bool _started = false;
  Timer? _light;

  PayrollPaymentsCubit get _cubit => context.read<PayrollPaymentsCubit>();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final router = LocationQuery.ownedBy(context);
    if (router != null) {
      _applyLocation({
        for (final key in PayrollPaymentsAddress.keys)
          key: LocationQuery.read(router, key),
      });
    }
    unawaited(_cubit.load());
    unawaited(_readCash());
  }

  @override
  void dispose() {
    _light?.cancel();
    super.dispose();
  }

  void _applyLocation(Map<String, String?> values) => _cubit.applyLocation(
    PayrollPaymentsAddress.questionOf(values),
    openId: values[PayrollPaymentsAddress.payment],
    assistant: PayrollPaymentsAddress.assistantOf(values),
  );

  Future<void> _readCash() => _cubit.readCash(
    allowed:
        context.read<NetworkStatusCubit>().state &&
        PermissionGate.allows(context, const [Perm.treasuryRead]),
  );

  Future<void> _refresh() async {
    await _cubit.syncAndRefresh();
    if (mounted) await _readCash();
  }

  /// L'éclat d'une ligne s'éteint seul.
  void _dim() {
    _light?.cancel();
    _light = Timer(AppMotion.confirm * 2, _cubit.unlight);
  }

  Future<void> _reopen() async {
    final l10n = AppLocalizations.of(context)!;
    final view = _cubit.state.monthView;
    if (view == null) return;
    final month = PayrollPaymentLabels.monthTitle(context, view.month);
    final reason = await PaymentReasonPopin.show(
      context,
      PaymentReasonPopin(
        overtitle: l10n.payrollPaymentsReopen,
        title: month,
        body: l10n.payrollPaymentsReopenBody,
        field: l10n.payrollPaymentsReasonField,
        hint: l10n.payrollPaymentsReopenHint,
        confirm: l10n.payrollPaymentsReopen,
        icon: Icons.lock_open_outlined,
      ),
    );
    if (reason == null || !mounted) return;
    final notice = await _cubit.month.gesture(
      _cubit.state.monthView ?? view,
      PayrollGestureKind.reopen,
      reason: reason,
    );
    if (!mounted) return;
    notifyPayrollLocalWrite(context);
    await _cubit.refresh();
    if (!mounted) return;
    final rule = notice.rule;
    if (notice.kind == PayrollNoticeKind.reopened) {
      AppSnackBar.showSuccess(context, l10n.payrollPaymentsReopened);
    } else {
      AppSnackBar.showError(
        context,
        rule == null
            ? l10n.payrollPaymentsFailed
            : PayrollLabels.rule(l10n, rule, month: month),
      );
    }
  }

  @override
  Widget build(BuildContext context) => PermissionAware(
    builder: (context) {
      final online = context.watch<NetworkStatusCubit>().state;
      return MultiBlocListener(
        listeners: [
          BlocListener<NetworkStatusCubit, bool>(
            listener: (_, _) => unawaited(_readCash()),
          ),
          BlocListener<PayrollPaymentsCubit, PayrollPaymentsState>(
            listenWhen: (a, b) => a.lit != b.lit && b.lit != null,
            listener: (_, _) => _dim(),
          ),
        ],
        child: BlocBuilder<PayrollPaymentsCubit, PayrollPaymentsState>(
          builder: (context, state) => LocationParamsSync(
            current: PayrollPaymentsAddress.toParams(state),
            onLocation: _applyLocation,
            child: PaymentAssistants(
              child: PageRefreshScope(
                onRefresh: _refresh,
                child: AppPageBackground(
                  // Ouvrir un paiement commence en haut de page (I4).
                  key: ValueKey(state.openId),
                  width: PageContentWidth.wide,
                  topPadding: ExpenseLayout.pageTop(context),
                  child: LayoutBuilder(
                    builder: (context, box) =>
                        _body(context, state, box.maxWidth, online: online),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _body(
    BuildContext context,
    PayrollPaymentsState state,
    double width, {
    required bool online,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final rights = PaymentAccess.of(context);
    final canCreate = rights.canWrite || rights.canDeclare;
    final actions = PaymentActions(context, _cubit);
    final detail = state.openId != null && state.isReady;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!online && canCreate) ...[
          DashboardOfflineNote(message: l10n.payrollPaymentsOffline),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (detail)
          PaymentDetail(
            state: state,
            actions: actions,
            width: width,
            online: online,
            onOpenRecord: (staff) => PayrollLinks.go(
              context,
              AppRoutesNames.hrPayrollRecordPath(staff),
            ),
          )
        else ...[
          PaymentsBanner(
            state: state,
            cubit: _cubit,
            width: width,
            canCreate: canCreate,
          ),
          const SizedBox(height: AppSpacing.lg),
          switch (state.load) {
            PayrollPaymentsLoad.loading => const PaymentsLoading(),
            PayrollPaymentsLoad.failure => StaffResultsErrorState(
              failure: state.failure,
              onRetry: () => unawaited(_cubit.load()),
            ),
            PayrollPaymentsLoad.ready => PaymentsList(
              state: state,
              actions: actions,
              onCreate: canCreate
                  ? () => _cubit.openAssistant(
                      const PayrollAssistantRequest(PayrollAssistant.salaries),
                    )
                  : null,
              onReopen: () => unawaited(_reopen()),
              onOpenStaff: () => context.go(AppRoutesNames.hrPersonnelFile),
            ),
          },
        ],
      ],
    );
  }
}
