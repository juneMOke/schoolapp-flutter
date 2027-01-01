import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_layout.dart';
import 'package:school_app_flutter/core/components/refresh/page_refresh_scope.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/core/navigation/location_query.dart';
import 'package:school_app_flutter/core/offline/network_status_cubit.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tight_text_theme.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/expense/presentation/pages/expense_register_actions.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_gesture_receipts.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_navigation.dart';
import 'package:school_app_flutter/features/expense/presentation/pages/expense_declaration_actions.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_gesture.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/gateway/payments_gateway.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/features/expense/queue_v2/presentation/bloc/expense_queue_v2_cubit.dart';
import 'package:school_app_flutter/features/expense/queue_v2/presentation/helpers/expense_queue_address.dart';
import 'package:school_app_flutter/features/expense/queue_v2/presentation/pages/expense_queue_v2_batch.dart';
import 'package:school_app_flutter/features/expense/queue_v2/presentation/pages/expense_queue_v2_body.dart';
import 'package:school_app_flutter/features/expense/queue_v2/presentation/widgets/expense_queue_scope.dart';

/// Dépenses ▸ Validations (v2) : trancher les demandes, viser ce que la
/// caisse a déjà payé. La lecture est locale ; décider exige le réseau.
class ExpenseQueueV2Page extends StatelessWidget {
  const ExpenseQueueV2Page({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => getIt<ExpenseQueueV2Cubit>()),
      BlocProvider(create: (_) => getIt<NetworkStatusCubit>()..start()),
    ],
    child: const PaymentsGateway(
      child: TightTextTheme(child: ExpenseQueueV2Screen()),
    ),
  );
}

class ExpenseQueueV2Screen extends StatefulWidget {
  const ExpenseQueueV2Screen({super.key});

  @override
  State<ExpenseQueueV2Screen> createState() => _ExpenseQueueV2ScreenState();
}

class _ExpenseQueueV2ScreenState extends State<ExpenseQueueV2Screen> {
  final _listKey = GlobalKey();
  bool _started = false;

  ExpenseQueueV2Cubit get _cubit => context.read<ExpenseQueueV2Cubit>();

  ExpenseRegisterActions get _actions {
    // Lu maintenant : une fiche peut survivre à l'écran qui l'a ouverte.
    final network = context.read<NetworkStatusCubit>();
    return ExpenseRegisterActions(
      context,
      host: _cubit,
      online: () => network.state,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cubit.animates = !MediaQuery.disableAnimationsOf(context);
    if (_started) return;
    _started = true;
    final router = LocationQuery.ownedBy(context);
    if (router != null) {
      final values = {
        for (final key in ExpenseQueueAddress.keys)
          key: LocationQuery.read(router, key),
      };
      // Une adresse nue ne dit rien : la session décide.
      if (values.values.any((v) => v != null)) _applyLocation(values);
    }
    _cubit.load();
  }

  void _applyLocation(Map<String, String?> values) => _cubit.ask(
    ExpenseQueueAddress.questionOf(values),
    page: ExpenseQueueAddress.pageOf(values),
    remember: false,
  );

  void _setPage(int page) {
    _cubit.setPage(page);
    final target = _listKey.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppMotion.modeSwitch,
      curve: AppMotion.outCurve,
    );
  }

  void _openToPay() {
    final l10n = AppLocalizations.of(context)!;
    _cubit.handOffToPay(l10n.depValToPay);
    openExpenseRegister(context, title: l10n.subMenuExpenseRegister);
  }

  Future<void> _batch(ExpenseGesture gesture, String note) {
    final di = getIt;
    return ExpenseQueueV2Batch(
      context,
      cubit: _cubit,
      receipts: di.isRegistered<ExpenseGestureReceipts>()
          ? di<ExpenseGestureReceipts>()
          : null,
      actorName: _actions.agentName,
      onWritten: _actions.notifyLocalWrite,
    ).run(gesture, note);
  }

  @override
  Widget build(BuildContext context) => PermissionAware(
    builder: (context) {
      final online = context.watch<NetworkStatusCubit>().state;
      final accountId = PermissionGate.maybeBlocOf(context)?.state.user?.id;
      return BlocBuilder<ExpenseQueueV2Cubit, ExpenseQueueV2State>(
        builder: (context, state) => LocationParamsSync(
          current: ExpenseQueueAddress.toParams(state.question, state.page),
          quietKeys: ExpenseQueueAddress.quietKeys,
          onLocation: _applyLocation,
          child: PageRefreshScope(
            onRefresh: _cubit.refresh,
            refreshOnSynced: true,
            child: AppPageBackground(
              width: PageContentWidth.wide,
              topPadding: ExpenseLayout.pageTop(context),
              child: ExpenseQueueV2Body(
                state: state,
                cubit: _cubit,
                listKey: _listKey,
                loadVoucher: ExpenseDeclarationActions(
                  context,
                  host: _cubit,
                ).support?.loadVoucher,
                onToPay: _openToPay,
                onBatch: _batch,
                onPage: _setPage,
                scope: ExpenseQueueScope(
                  types: state.snapshot.typesById,
                  today: state.today,
                  accountId: accountId == null || accountId.isEmpty
                      ? null
                      : accountId,
                  online: online,
                  canDecide: PermissionGate.allowsAccess(
                    context,
                    kExpenseDecideAccess,
                  ),
                  canWrite: PermissionGate.allowsAccess(
                    context,
                    kExpenseWriteAccess,
                  ),
                  selection: state.selection,
                  notes: state.snapshot.declarationNotes,
                  leaving: state.leaving,
                  sending: state.sending,
                  onSelect: _cubit.toggleOne,
                  onOpen: (expense, {refusing = false}) =>
                      _actions.open(expense, startRefusing: refusing),
                  onGesture: (expense, gesture, {note = ''}) =>
                      _actions.applyGesture(expense, gesture, note: note),
                  onEdit: _actions.edit,
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
