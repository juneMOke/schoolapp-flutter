import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/navigation/route_exit_guard.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/helpers/account_tones.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/bloc/cashier_collect_cubit.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/bloc/cashier_collect_state.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/helpers/collect_failure_text.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/pages/cashier_collect_body.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_abandon_dialog.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_confirm_dialog.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// Finances ▸ Encaissement ▸ compte ▸ encaisser (v2, R5-R11). Rend au compte
/// l'id du versement écrit.
class CashierCollectPage extends StatelessWidget {
  final String studentId;
  final CollectPreset preset;

  const CashierCollectPage({
    super.key,
    required this.studentId,
    required this.preset,
  });

  /// I4 : ce que l'adresse demande de cocher.
  static CollectPreset presetOf(Map<String, String> query) {
    if (query['cocher'] == 'retards') return const CollectLate();
    if (query['frais'] case final key? when key.isNotEmpty) {
      return CollectFee(key);
    }
    return const CollectNothing();
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<CashierCollectCubit>(),
    child: _CollectView(studentId: studentId, preset: preset),
  );
}

class _CollectView extends StatefulWidget {
  final String studentId;
  final CollectPreset preset;

  const _CollectView({required this.studentId, required this.preset});

  @override
  State<_CollectView> createState() => _CollectViewState();
}

class _CollectViewState extends State<_CollectView> {
  bool _started = false;

  CashierCollectCubit get _cubit => context.read<CashierCollectCubit>();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AcademicYearContextBloc>().add(
        const AcademicYearContextRequested(),
      );
    });
    _load();
  }

  void _load() {
    final year = context
        .read<AcademicYearContextBloc>()
        .state
        .context
        ?.academicYear
        .id;
    if (year != null) _cubit.load(widget.studentId, year, widget.preset);
  }

  /// ×, Échap, fil d'Ariane : la garde de la route pose la question (R11).
  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutesNames.cashierAccountPath(widget.studentId));
    }
  }

  Future<void> _submit() async {
    final state = _cubit.state;
    final account = state.account;
    if (account == null || state.block != null) return;
    final ok = await showCollectConfirmDialog(
      context,
      studentName: PersonNameFormat.full(
        lastName: account.student.lastName,
        surname: account.student.surname,
        firstName: account.student.firstName,
      ),
      plan: state.plan,
      cash: state.cash,
      edgeOf: (key) => AccountTones.fee(
        account.fees.indexWhere((f) => f.key == key).clamp(0, 99),
      ),
      onCollect: () async {
        await _cubit.submit();
        return _cubit.state.submit == CollectSubmit.done;
      },
    );
    if (!mounted || !ok) return;
    // R10 : encaissé — le compte se relit et ouvrira le reçu.
    RouteExitGuard.release(context);
    context.pop(_cubit.state.paymentId);
  }

  void _onState(BuildContext context, CashierCollectState state) {
    final l10n = AppLocalizations.of(context)!;
    switch (state.submit) {
      case CollectSubmit.failed:
        AppSnackBar.showError(
          context,
          collectFailureText(l10n, state.submitFailure),
        );
      case CollectSubmit.idle || CollectSubmit.writing || CollectSubmit.done:
        break;
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<AcademicYearContextBloc, AcademicYearContextState>(
        listenWhen: (p, c) =>
            p.context?.academicYear.id != c.context?.academicYear.id,
        listener: (_, _) => _load(),
        child: BlocConsumer<CashierCollectCubit, CashierCollectState>(
          listenWhen: (p, c) => p.submit != c.submit,
          listener: _onState,
          builder: (context, state) => RouteExitGuard(
            isBusy: () => _cubit.state.submit == CollectSubmit.writing,
            hasUnsavedWork: () => _cubit.state.started,
            confirmExit: () => showCollectAbandonDialog(context),
            child: CallbackShortcuts(
              bindings: {
                const SingleActivator(LogicalKeyboardKey.escape): _close,
              },
              child: Focus(
                autofocus: true,
                child: AppPageBackground(
                  width: PageContentWidth.wide,
                  scrollable: true,
                  child: CashierCollectBody(
                    state: state,
                    cubit: _cubit,
                    today: _cubit.today,
                    onClose: _close,
                    onAccount: _close,
                    onSubmit: _submit,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
