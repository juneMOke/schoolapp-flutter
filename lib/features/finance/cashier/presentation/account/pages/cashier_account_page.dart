import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/core/widgets/app_confirmation_dialog.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/session_write_gate.dart';
import 'package:school_app_flutter/features/documents/presentation/widgets/editique_document_dialog.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/widgets/account_fee_sheet.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/components/refresh/page_refresh_scope.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/bloc/cashier_account_cubit.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/helpers/receipt_from_account.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_v1_correction.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/show_receipt_sheet.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/bloc/cashier_account_state.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/pages/cashier_account_body.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';
import 'package:url_launcher/url_launcher.dart';

/// Finances ▸ Encaissement ▸ compte d'un élève (v2, R4), lu sur la tablette.
/// L'élève vit dans l'adresse (Q2) ; F5, la page tirée ou la fin d'une
/// synchro relisent le compte.
///
/// Les gestes d'écriture (encaisser, relevé) s'éteignent sans le droit ou en
/// session en lecture seule.
class CashierAccountPage extends StatelessWidget {
  final String studentId;

  const CashierAccountPage({super.key, required this.studentId});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<CashierAccountCubit>(),
    child: _AccountView(studentId: studentId),
  );
}

class _AccountView extends StatefulWidget {
  final String studentId;

  const _AccountView({required this.studentId});

  @override
  State<_AccountView> createState() => _AccountViewState();
}

class _AccountViewState extends State<_AccountView> {
  bool _started = false;

  CashierAccountCubit get _cubit => context.read<CashierAccountCubit>();

  String? get _yearId =>
      context.read<AcademicYearContextBloc>().state.context?.academicYear.id;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Chaque page demande son année : un lien ouvert à froid n'en a pas.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AcademicYearContextBloc>().add(
        const AcademicYearContextRequested(),
      );
    });
    _load();
  }

  @override
  void didUpdateWidget(_AccountView old) {
    super.didUpdateWidget(old);
    if (old.studentId != widget.studentId) _load();
  }

  Future<void> _load() async {
    final year = _yearId;
    if (year != null) await _cubit.load(widget.studentId, year);
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutesNames.facturations);
    }
  }

  /// L'encaissement v2 (R5) ; au retour, le compte se relit (R10).
  Future<void> _collect({bool late = false, String? feeKey}) async {
    final paymentId = await context.push<String>(
      AppRoutesNames.cashierCollectPath(
        widget.studentId,
        late: late,
        feeKey: feeKey,
      ),
    );
    if (!mounted) return;
    await _cubit.refresh();
    if (!mounted || paymentId == null) return;
    // R10 : le reçu de ce qu'on vient d'encaisser s'ouvre sur le compte relu.
    final payment = _cubit.state.account?.payments
        .where((p) => p.id == paymentId)
        .firstOrNull;
    if (payment != null) await _openPayment(payment);
  }

  /// L'œil d'un paiement : la fiche du reçu (F3), avec sa correction v1.
  Future<void> _openPayment(AccountPayment payment) async {
    final account = _cubit.state.account;
    if (account == null || payment.amounts.isEmpty) return;
    final model = receiptFromAccountPayment(account, payment, _yearId);
    final result = await showReceiptSheet(
      context,
      model: model,
      onCorrect: finDashV1Correction(context, model),
    );
    if (!mounted) return;
    if (result.cancelled) await _cubit.refresh();
  }

  /// I7 : le relevé de compte, pièce numérotée émise en ligne. Chaque
  /// émission consomme un numéro : on confirme d'abord, comme la v1.
  Future<void> _statement() async {
    final year = _yearId;
    if (year == null) return;
    final l10n = AppLocalizations.of(context)!;
    if (!await getIt<ConnectivityService>().isOnline()) {
      if (mounted) {
        AppSnackBar.showWarning(context, l10n.finBillStatementOffline);
      }
      return;
    }
    if (!mounted) return;
    final confirmed = await showAppConfirmationDialog(
      context: context,
      title: l10n.finBillStatementConfirmTitle,
      message: l10n.finBillStatementConfirmBody,
      confirmLabel: l10n.finBillStatementConfirmAction,
      cancelLabel: l10n.cancel,
      headerIcon: Icons.receipt_long_outlined,
      confirmIcon: Icons.description_outlined,
    );
    if (!confirmed || !mounted) return;
    await showEditiqueAccountStatementDialog(
      context,
      studentId: widget.studentId,
      academicYearId: year,
    );
  }

  /// I7 : l'œil d'un frais ouvre ses versements ; « Encaisser ce frais »
  /// part de là (I4).
  Future<void> _openFee(AccountFee fee, {required bool canCollect}) async {
    final account = _cubit.state.account;
    if (account == null) return;
    final choice = await showAccountFeeSheet(
      context,
      fee: fee,
      payments: account.payments,
      canCollect: canCollect,
    );
    if (!mounted) return;
    switch (choice) {
      case AccountFeeOpenPayment(:final payment):
        await _openPayment(payment);
      case AccountFeeCollect():
        await _collect(feeKey: fee.key);
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Encaisser scelle un reçu : les deux droits, et pas en lecture seule.
    final writable = !SessionWriteGate.blocksWritesOf(context);
    final canCollect =
        writable && PermissionGate.allowsAccess(context, kPaymentCollectAccess);
    final canStatement =
        writable && PermissionGate.allows(context, const [Perm.editiqueWrite]);
    return BlocListener<AcademicYearContextBloc, AcademicYearContextState>(
      listenWhen: (p, c) =>
          p.context?.academicYear.id != c.context?.academicYear.id,
      listener: (_, _) => _load(),
      child: BlocBuilder<CashierAccountCubit, CashierAccountState>(
        builder: (context, state) => PageRefreshScope(
          onRefresh: _cubit.refresh,
          refreshOnSynced: true,
          child: AppPageBackground(
            width: PageContentWidth.wide,
            scrollable: true,
            child: CashierAccountBody(
              state: state,
              today: _cubit.today,
              actions: AccountActions(
                back: _back,
                retry: _cubit.refresh,
                call: (phone) => launchUrl(
                  Uri(scheme: 'tel', path: phone.replaceAll(' ', '')),
                ),
                collect: canCollect ? _collect : null,
                collectLate: canCollect ? () => _collect(late: true) : null,
                statement: canStatement ? _statement : null,
                openFee: (fee) => _openFee(fee, canCollect: canCollect),
                openPayment: _openPayment,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
