import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_layout.dart';
import 'package:school_app_flutter/core/offline/network_status_cubit.dart';
import 'package:school_app_flutter/core/navigation/location_query.dart';
import 'package:school_app_flutter/core/components/refresh/page_refresh_scope.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/core/theme/tight_text_theme.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/bloc/salaries_cubit.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/helpers/salaries_address.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/pages/salaries_actions.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/pages/salaries_body.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/bloc/payroll_payments_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/gateway/payments_gateway.dart';

/// Dépenses ▸ Dépenses salariales : la Paie, vue du côté de la caisse. Les
/// ordres de paiement, le journal des sorties, les avances et la caisse.
/// Tout se lit sur la tablette ; verser part par la file d'envoi.
class SalariesPage extends StatelessWidget {
  const SalariesPage({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => getIt<SalariesCubit>()),
      BlocProvider(create: (_) => getIt<NetworkStatusCubit>()..start()),
    ],
    child: const PaymentsGateway(
      child: _PaymentsFollower(child: TightTextTheme(child: SalariesScreen())),
    ),
  );
}

/// Un versement fait par un paiement change la caisse : la page relit.
class _PaymentsFollower extends StatelessWidget {
  final Widget child;

  const _PaymentsFollower({required this.child});

  @override
  Widget build(BuildContext context) => PaymentsGateway.of(context) == null
      ? child
      : BlocListener<PayrollPaymentsCubit, PayrollPaymentsState>(
          listenWhen: (a, b) => a.isReady && a.overview != b.overview,
          listener: (context, _) => context.read<SalariesCubit>().refresh(),
          child: child,
        );
}

class SalariesScreen extends StatefulWidget {
  const SalariesScreen({super.key});

  @override
  State<SalariesScreen> createState() => _SalariesScreenState();
}

class _SalariesScreenState extends State<SalariesScreen> {
  final _search = TextEditingController();
  bool _started = false;

  SalariesCubit get _cubit => context.read<SalariesCubit>();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final router = LocationQuery.ownedBy(context);
    if (router != null) {
      final values = {
        for (final key in SalariesAddress.keys)
          key: LocationQuery.read(router, key),
      };
      // Une adresse nue ne dit rien : la session décide.
      if (values.values.any((v) => v != null)) _applyLocation(values);
    }
    _cubit.load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _applyLocation(Map<String, String?> values) => _cubit.ask(
    SalariesAddress.questionOf(
      values,
    ).copyWith(search: _cubit.state.question.search),
    remember: false,
  );

  @override
  Widget build(BuildContext context) => PermissionAware(
    builder: (context) {
      final actions = SalariesActions(
        context,
        _cubit,
        canPay: PermissionGate.allowsAccess(context, kPayrollWriteAccess),
        network: context.read<NetworkStatusCubit>(),
      );
      final online = context.watch<NetworkStatusCubit>().state;
      return BlocBuilder<SalariesCubit, SalariesState>(
        builder: (context, state) => LocationParamsSync(
          current: SalariesAddress.toParams(state.question),
          onLocation: _applyLocation,
          child: PageRefreshScope(
            onRefresh: _cubit.syncAndRefresh,
            child: AppPageBackground(
              width: PageContentWidth.wide,
              topPadding: ExpenseLayout.pageTop(context),
              child: SalariesBody(
                state: state,
                cubit: _cubit,
                actions: actions,
                online: online,
                search: _search,
              ),
            ),
          ),
        ),
      );
    },
  );
}
