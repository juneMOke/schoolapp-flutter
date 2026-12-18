import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
/// En attendant le relevé v2, « Relevé de compte » et l'œil d'un frais
/// ouvrent le compte v1 de l'élève, qui sait encore le faire.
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
  Future<void> _collect({bool late = false}) async {
    final paymentId = await context.push<String>(
      AppRoutesNames.cashierCollectPath(widget.studentId, late: late),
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

  /// Le compte v1 de l'élève, provisoirement (voir la classe).
  Future<void> _legacy() async {
    final year = _yearId;
    if (year == null) return;
    await context.push(
      AppRoutesNames.facturationDetailPath(
        studentId: widget.studentId,
        academicYearId: year,
      ),
    );
    if (!mounted) return;
    await _cubit.refresh();
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<AcademicYearContextBloc, AcademicYearContextState>(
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
                  collect: _collect,
                  collectLate: () => _collect(late: true),
                  statement: _legacy,
                  openFee: (_) => _legacy(),
                  openPayment: _openPayment,
                ),
              ),
            ),
          ),
        ),
      );
}
