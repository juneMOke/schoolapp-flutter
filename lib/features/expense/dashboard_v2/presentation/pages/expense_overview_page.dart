import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_layout.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_navigation.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_register_address.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/helpers/expense_overview_address.dart';
import 'package:school_app_flutter/core/navigation/location_query.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/bloc/expense_overview_cubit.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/core/components/refresh/page_refresh_scope.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/pages/expense_overview_body.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:school_app_flutter/core/theme/tight_text_theme.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Dépenses ▸ Tableau de bord (v2) : ce qui est sorti, ce qui reste à payer,
/// ce qui attend. Les chiffres viennent du serveur ; hors ligne, sa dernière
/// réponse, datée.
class ExpenseOverviewPage extends StatelessWidget {
  const ExpenseOverviewPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<ExpenseOverviewCubit>(),
    child: const TightTextTheme(child: ExpenseOverviewScreen()),
  );
}

class ExpenseOverviewScreen extends StatefulWidget {
  const ExpenseOverviewScreen({super.key});

  @override
  State<ExpenseOverviewScreen> createState() => _ExpenseOverviewScreenState();
}

class _ExpenseOverviewScreenState extends State<ExpenseOverviewScreen> {
  bool _started = false;

  ExpenseOverviewCubit get _cubit => context.read<ExpenseOverviewCubit>();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final router = LocationQuery.ownedBy(context);
    if (router != null) {
      final values = {
        for (final key in ExpenseOverviewAddress.keys)
          key: LocationQuery.read(router, key),
      };
      // Une adresse nue ne dit rien : la session décide.
      if (values.values.any((v) => v != null)) _applyLocation(values);
    }
    _cubit.load();
  }

  void _applyLocation(Map<String, String?> values) => _cubit.applyAddress(
    ExpenseRegisterAddress.periodOf(values),
    cumulative: ExpenseOverviewAddress.cumulativeOf(values),
  );

  void _openRegister() => openExpenseRegister(
    context,
    title: AppLocalizations.of(context)!.subMenuExpenseRegister,
  );

  void _openQueue({required bool visa}) {
    _cubit.askValidations(visa: visa);
    openExpenseQueue(
      context,
      title: AppLocalizations.of(context)!.subMenuExpenseQueue,
    );
  }

  ExpenseOverviewLinks _links(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ExpenseOverviewLinks(
      onToPay: () {
        _cubit.handOffToPay(l10n.depTdbTileToPay);
        _openRegister();
      },
      onRequests: () => _openQueue(visa: false),
      onVisa: () => _openQueue(visa: true),
      onSalaries: PermissionGate.allowsAccess(context, kPayrollReadAccess)
          ? () =>
                openExpenseSalaries(context, title: l10n.subMenuExpenseSalaries)
          : null,
      onExpenses: (ids, label, {currency}) {
        _cubit.handOffIds(ids, label, currency: currency);
        _openRegister();
      },
      onSource: (label, source) {
        _cubit.handOffPaid(label: label, source: source);
        _openRegister();
      },
      onPaid: (label, {required currency, range, typeIds = const {}}) {
        _cubit.handOffPaid(
          label: label,
          range: range,
          typeIds: typeIds,
          currency: currency,
        );
        _openRegister();
      },
      onNew: PermissionGate.allowsAccess(context, kExpenseWriteAccess)
          ? () {
              _cubit.askNewRequest();
              _openRegister();
            }
          : null,
    );
  }

  @override
  Widget build(BuildContext context) => PermissionAware(
    builder: (context) =>
        BlocBuilder<ExpenseOverviewCubit, ExpenseOverviewState>(
          builder: (context, state) => LocationParamsSync(
            current: ExpenseOverviewAddress.toParams(
              state.period,
              cumulative: state.cumulative,
            ),
            onLocation: _applyLocation,
            child: PageRefreshScope(
              onRefresh: _cubit.refresh,
              refreshOnSynced: true,
              child: DashboardMotionScope(
                motion: DashboardMotion.v21,
                child: AppPageBackground(
                  width: PageContentWidth.wide,
                  topPadding: ExpenseLayout.pageTop(context),
                  child: ExpenseOverviewBody(
                    state: state,
                    cubit: _cubit,
                    links: _links(context),
                  ),
                ),
              ),
            ),
          ),
        ),
  );
}
