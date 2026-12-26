import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_layout.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/features/expense/presentation/pages/expense_recurrence_actions.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/recurrence/expense_recurrence_reminders.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_recurrence_series.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_gesture.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_period.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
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
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/presentation/pages/expense_register_actions.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_filter.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/bloc/expense_register_v2_cubit.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/bloc/expense_register_v2_state.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_register_address.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/pages/expense_register_v2_body.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/list/expense_row_scope.dart';

/// Dépenses ▸ Registre des dépenses (v2), lu sur la tablette. Période,
/// filtres et page vivent dans l'adresse ; F5, la page tirée ou la fin d'une
/// synchro relisent en les gardant.
class ExpenseRegisterV2Page extends StatelessWidget {
  const ExpenseRegisterV2Page({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => getIt<ExpenseRegisterV2Cubit>()),
      BlocProvider(create: (_) => getIt<NetworkStatusCubit>()..start()),
    ],
    child: const TightTextTheme(child: ExpenseRegisterV2View()),
  );
}

class ExpenseRegisterV2View extends StatefulWidget {
  const ExpenseRegisterV2View({super.key});

  @override
  State<ExpenseRegisterV2View> createState() => _ExpenseRegisterV2ViewState();
}

class _ExpenseRegisterV2ViewState extends State<ExpenseRegisterV2View> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  final _listKey = GlobalKey();
  bool _started = false;
  String? _flashId;
  ExpenseGesture? _flashDone;
  int _flashes = 0;

  ExpenseRegisterV2Cubit get _cubit => context.read<ExpenseRegisterV2Cubit>();

  ExpenseRegisterActions get _actions {
    // Lu maintenant : une fiche peut survivre à l'écran qui l'a ouverte.
    final network = context.read<NetworkStatusCubit>();
    return ExpenseRegisterActions(
      context,
      host: _cubit,
      online: () => network.state,
      onMoved: (id, {done}) {
        _cubit.reveal(id);
        setState(() {
          _flashId = id;
          _flashDone = done;
          _flashes++;
        });
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final router = LocationQuery.ownedBy(context);
    if (router != null) {
      final values = {
        for (final key in ExpenseRegisterAddress.keys)
          key: LocationQuery.read(router, key),
      };
      // Une adresse nue ne dit rien : la session et le renvoi décident.
      if (values.values.any((v) => v != null)) _applyLocation(values);
    }
    _text.text = _cubit.state.filter.text;
    _open();
  }

  Future<void> _open() async {
    final asked = _cubit.takeNewRequest();
    await _cubit.load();
    // Les rubriques d'abord : le formulaire les propose.
    if (asked && mounted) await _actions.create();
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _applyLocation(Map<String, String?> values) {
    final filter = ExpenseRegisterAddress.filterOf(values);
    if (_text.text != filter.text) _text.text = filter.text;
    final asked = ExpenseRegisterAddress.periodOf(values);
    // « Toutes dates » n'appartient qu'à un renvoi : rechargée sans lui et
    // sans filtre, l'adresse ne dit plus rien.
    final orphan =
        asked?.scope == ExpenseRegisterScope.all &&
        !filter.isActive &&
        _cubit.state.origin == null;
    _cubit.applyAddress(
      (orphan ? null : asked) ?? _cubit.state.period,
      filter,
      ExpenseRegisterAddress.pageOf(values),
    );
  }

  void _setFilter(ExpenseRegisterFilter filter) {
    if (_text.text != filter.text) _text.text = filter.text;
    _cubit.setFilter(filter);
  }

  void _clearAll() {
    _text.clear();
    _cubit.clearFilters();
  }

  /// La page suivante remonte au début de la liste, en douceur (I12).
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

  Future<void> _act(Expense expense, ExpenseRowAct act) => switch (act) {
    // Le motif du refus, la photo du bon : la fiche les porte.
    ExpenseRowAct.refuse => _actions.open(expense, startRefusing: true),
    ExpenseRowAct.visa => _actions.open(expense),
    ExpenseRowAct.correct => _actions.correctAndResend(expense),
    _ => _actions.applyGesture(expense, act.gesture),
  };

  /// Préparer dépose une demande : le droit d'écrire l'ouvre.
  Widget? _reminders(ExpenseRegisterV2State state, String? accountId) {
    final due = ExpenseRecurrenceSeries.announced(
      state.snapshot.expenses,
      state.today,
    );
    if (due.isEmpty) return null;
    return PermissionGate.access(
      kExpenseWriteAccess,
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppDimensions.depBlockGap),
        child: ExpenseRecurrenceReminders(
          series: due,
          types: state.snapshot.typesById,
          today: state.today,
          onPrepare: _actions.prepare,
          onSkip: _actions.skip,
          stopOf: (series) =>
              ExpenseRecurrenceActions.canStop(context, series, accountId)
              ? () => _actions.stop(series)
              : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final online = context.watch<NetworkStatusCubit>().state;
    final accountId = PermissionGate.maybeBlocOf(context)?.state.user?.id;
    return BlocBuilder<ExpenseRegisterV2Cubit, ExpenseRegisterV2State>(
      builder: (context, state) => LocationParamsSync(
        current: ExpenseRegisterAddress.toParams(
          state.period,
          state.filter,
          state.page,
        ),
        quietKeys: ExpenseRegisterAddress.quietKeys,
        onLocation: _applyLocation,
        child: PageActionShortcut(
          action: PageAction.find,
          onInvoke: _focus.requestFocus,
          child: PageRefreshScope(
            onRefresh: _cubit.refresh,
            refreshOnSynced: true,
            child: AppPageBackground(
              width: PageContentWidth.wide,
              topPadding: ExpenseLayout.pageTop(context),
              child: ExpenseRegisterV2Body(
                state: state,
                listKey: _listKey,
                controller: _text,
                focusNode: _focus,
                scope: ExpenseRowScope(
                  types: state.snapshot.typesById,
                  today: state.today,
                  accountId: accountId == null || accountId.isEmpty
                      ? null
                      : accountId,
                  online: online,
                  onOpen: _actions.open,
                  onAct: _act,
                  onDuplicate: _actions.duplicate,
                  messageCounts: state.snapshot.messageCounts,
                  flashId: _flashId,
                  flashTrigger: _flashes,
                  flashDone: _flashDone,
                ),
                onCreate: _actions.create,
                onPeriod: _cubit.setPeriod,
                onTile: _cubit.toggleTile,
                onFilter: _setFilter,
                onClearOrigin: _cubit.clearOrigin,
                onClearAll: _clearAll,
                onToggleDay: _cubit.toggleDay,
                onToggleAll: _cubit.toggleAll,
                onPage: _setPage,
                onRetry: _cubit.load,
                reminders: _reminders(state, accountId),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
