import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/navigation/route_exit_guard.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_correction_reason.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/payment_correction_target_cubit.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/helpers/account_tones.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/navigation/cashier_account_transition.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/bloc/cashier_collect_cubit.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/bloc/cashier_collect_state.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/bloc/collect_receipt_cubit.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/helpers/collect_failure_text.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/pages/cashier_collect_body.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_abandon_dialog.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_confirm_dialog.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_done_view.dart';
import 'package:school_app_flutter/features/finance/offline/domain/payment_receipt_resolver.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/ticket_print_status_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// Finances ▸ Encaissement ▸ compte ▸ encaisser (v2, R5-R11). Rend au compte
/// l'id du versement écrit.
class CashierCollectPage extends StatelessWidget {
  final String studentId;
  final CollectPreset preset;

  /// L'année du versement à corriger ; absente, l'année en cours.
  final String? academicYearId;

  const CashierCollectPage({
    super.key,
    required this.studentId,
    required this.preset,
    this.academicYearId,
  });

  /// I4 : ce que l'adresse demande de cocher.
  static CollectPreset presetOf(Map<String, String> query) {
    if (query[AppRoutesNames.collectCorrectParam] case final id?
        when id.isNotEmpty) {
      return CollectReplacing(
        paymentId: id,
        reason:
            PaymentCorrectionReason.fromCode(
              query[AppRoutesNames.collectReasonParam],
            ) ??
            PaymentCorrectionReason.wrongAmount,
        detail: query[AppRoutesNames.collectDetailParam],
      );
    }
    if (query['cocher'] == 'retards') return const CollectLate();
    if (query['frais'] case final key? when key.isNotEmpty) {
      return CollectFee(key);
    }
    return const CollectNothing();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => getIt<CashierCollectCubit>()),
      BlocProvider(
        create: (_) => CollectReceiptCubit(getIt<PaymentReceiptResolver>()),
      ),
      BlocProvider(create: (_) => getIt<TicketPrintStatusCubit>()),
      if (preset is CollectReplacing)
        BlocProvider(create: (_) => getIt<PaymentCorrectionTargetCubit>()),
    ],
    child: _CollectView(
      studentId: studentId,
      preset: preset,
      academicYearId: academicYearId,
    ),
  );
}

class _CollectView extends StatefulWidget {
  final String studentId;
  final CollectPreset preset;
  final String? academicYearId;

  const _CollectView({
    required this.studentId,
    required this.preset,
    this.academicYearId,
  });

  @override
  State<_CollectView> createState() => _CollectViewState();
}

class _CollectViewState extends State<_CollectView> {
  bool _started = false;

  /// Écrit : la page de fin remplace la saisie, et ne se recharge plus.
  CollectedPayment? _done;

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

  bool get _correcting => widget.preset is CollectReplacing;

  String? get _yearId =>
      widget.academicYearId ??
      context.read<AcademicYearContextBloc>().state.context?.academicYear.id;

  void _load() {
    if (_done != null) return;
    final year = _yearId;
    if (year != null) _cubit.load(widget.studentId, year, widget.preset);
  }

  /// ×, Échap, fil d'Ariane : la garde de la route pose la question (R11).
  /// Une fois encaissé, toute sortie rend au compte l'id du versement (R10).
  void _close() {
    final paymentId = _done?.paymentId;
    if (paymentId != null) RouteExitGuard.release(context);
    if (context.canPop()) {
      context.pop(paymentId);
    } else {
      context.go(AppRoutesNames.cashierAccountPath(widget.studentId));
    }
  }

  Future<void> _submit() async {
    // Retenu avant l'écriture : la page peut être recréée pendant.
    final cubit = _cubit;
    final state = cubit.state;
    final account = state.account;
    if (account == null || state.block != null) return;
    final receipts = context.read<CollectReceiptCubit>();
    final yearId = _yearId;
    CollectedPayment? written;
    final ok = await showCollectConfirmDialog(
      context,
      studentName: PersonNameFormat.full(
        lastName: account.student.lastName,
        surname: account.student.surname,
        firstName: account.student.firstName,
      ),
      plan: state.plan,
      cash: state.cash,
      correcting: _correcting,
      edgeOf: (key) => AccountTones.fee(
        account.fees.indexWhere((f) => f.key == key).clamp(0, 99),
      ),
      onCollect: () async {
        await cubit.submit();
        final id = cubit.state.paymentId;
        if (cubit.state.submit != CollectSubmit.done || id == null) {
          return (ok: false, receiptNumber: null);
        }
        written = (
          paymentId: id,
          // L'élève du compte montré : une correction a pu en changer.
          studentId: account.student.studentId,
          academicYearId: yearId,
          amounts: state.cash?.collected ?? state.plan.toReceive,
          at: state.correction?.paidAt ?? DateTime.now(),
        );
        final receipt = await receipts.read(id);
        return (
          ok: true,
          receiptNumber: receipt.isPrintable ? receipt.number : null,
        );
      },
    );
    if (!mounted || !ok || written == null) return;
    // M10 : encaissé — la page de fin glisse à la place de la saisie.
    setState(() => _done = written);
  }

  void _onState(BuildContext context, CashierCollectState state) {
    final l10n = AppLocalizations.of(context)!;
    switch (state.submit) {
      case CollectSubmit.failed:
        AppSnackBar.showError(
          context,
          collectFailureText(
            l10n,
            state.submitFailure,
            correcting: _correcting,
          ),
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
            confirmExit: () =>
                showCollectAbandonDialog(context, correcting: _correcting),
            child: CallbackShortcuts(
              bindings: {
                const SingleActivator(LogicalKeyboardKey.escape): _close,
              },
              child: Focus(
                autofocus: true,
                child: PopScope(
                  canPop: _done == null,
                  onPopInvokedWithResult: (popped, _) {
                    if (!popped) _close();
                  },
                  child: AppPageBackground(
                    width: PageContentWidth.wide,
                    scrollable: true,
                    topPadding: cashierCrumbTop(context),
                    child: CashierCollectBody(
                      done: _done,
                      state: state,
                      cubit: _cubit,
                      today: _cubit.today,
                      onClose: _close,
                      onAccount: _close,
                      onSubmit: _submit,
                      academicYearId: _yearId,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
