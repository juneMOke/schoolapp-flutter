import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/core/navigation/screen_back_scope.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_account.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_month_view.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_accounts.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_payment_use_cases.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_state.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/records/payroll_record_bottom_bar.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/records/payroll_record_hero.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/records/payroll_record_sheet.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/records/payroll_record_view.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/records/payroll_records_list.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/records/payroll_records_query.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/v2/payroll_accounts_host.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/v2/payroll_hero.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/states/staff_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// RH · Paie ▸ Dossiers salariés : la liste des comptes, puis le dossier d'un
/// agent. L'agent, le mois et l'onglet vivent dans l'adresse ; lecture 100 %
/// locale, rien ne se verse ici.
class PayrollRecordsScreen extends StatefulWidget {
  const PayrollRecordsScreen({super.key});

  @override
  State<PayrollRecordsScreen> createState() => _PayrollRecordsScreenState();
}

class _PayrollRecordsScreenState extends State<PayrollRecordsScreen> {
  PayrollRecordsQuery _query = const PayrollRecordsQuery();
  String? _agent;
  String? _month;
  PayrollRecordTab _tab = PayrollRecordTab.calculation;

  void _open(String? agent) => setState(() {
    _agent = agent;
    _month = null;
    _tab = PayrollRecordTab.calculation;
  });

  /// Un mois mal écrit ou à venir se lit comme le mois en cours.
  static String? _validMonth(String? value) =>
      value != null && RegExp(r'^\d{4}-(0[1-9]|1[0-2])$').hasMatch(value)
      ? value
      : null;

  @override
  Widget build(BuildContext context) => ScreenBackScope(
    canPop: _agent == null,
    onBack: () => _open(null),
    child: AppPageBackground(
      width: PageContentWidth.wide,
      bottomNavigationBar: switch (_agent) {
        final agent? => PayrollRecordBottomBar(agentId: agent),
        null => null,
      },
      child: LocationParamsSync(
        current: {
          AppRoutesNames.hrPayrollFilterParam: _query.filter.wire,
          AppRoutesNames.hrPayrollAgentParam: _agent,
          AppRoutesNames.hrPayrollMonthParam: _month,
          AppRoutesNames.hrPayrollTabParam: _tab.wire,
        },
        onLocation: (values) => setState(() {
          _query = PayrollRecordsQuery(
            filter: PayrollRecordsFilter.fromWire(
              values[AppRoutesNames.hrPayrollFilterParam],
            ),
            text: _query.text,
          );
          _agent = values[AppRoutesNames.hrPayrollAgentParam];
          _month = _validMonth(values[AppRoutesNames.hrPayrollMonthParam]);
          _tab = PayrollRecordTab.fromWire(
            values[AppRoutesNames.hrPayrollTabParam],
          );
        }),
        child: LayoutBuilder(
          builder: (context, box) => PayrollAccountsHost(
            loading: (context) =>
                _framed(box.maxWidth, const EteeloListSkeleton(rowCount: 8)),
            failed: (context, failure) => _framed(
              box.maxWidth,
              StaffResultsErrorState(
                failure: failure,
                onRetry: () => unawaited(PayrollAccountsHost.reload(context)),
              ),
            ),
            builder: (context, state, payments) =>
                _ready(context, state, payments, box.maxWidth),
          ),
        ),
      ),
    ),
  );

  Widget _framed(double width, Widget child) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        PayrollHero(
          title: l10n.payrollRecordsTitle,
          intro: l10n.payrollRecordsIntro,
          width: width,
          tiles: const [],
        ),
        child,
      ],
    );
  }

  Widget _ready(
    BuildContext context,
    PayrollState state,
    PayrollPaymentContext payments,
    double width,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final current = _currentView(state);
    if (current == null) {
      return _framed(width, const EteeloListSkeleton(rowCount: 8));
    }
    final accounts = PayrollAccounts.of(payments.ledger, current);
    final agent = _agent;
    if (agent == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          if (!state.snapshot.hasEverSynced)
            EteeloNotice.warning(l10n.payrollNotYetSynced),
          PayrollRecordsList(
            width: width,
            ledger: payments.ledger,
            accounts: accounts,
            currentMonth: state.currentMonth,
            query: _query,
            onQuery: (query) => setState(() => _query = query),
            onOpen: (account) => _open(account.staffMemberId),
          ),
        ],
      );
    }
    return PayrollRecordView(
      // Chaque agent rouvre son dossier du début, sur le mois en cours.
      key: ValueKey(agent),
      width: width,
      state: state,
      payments: payments,
      agentId: agent,
      openingMonth: _month,
      tab: _tab,
      rank: _rank(accounts, state, agent),
      onBack: () => _open(null),
      onMonth: (month) =>
          setState(() => _month = month == state.currentMonth ? null : month),
      onTab: (tab) => setState(() => _tab = tab),
    );
  }

  /// Le livre du mois en cours, quel que soit le mois affiché dans un dossier.
  PayrollMonthView? _currentView(PayrollState state) {
    for (final view in state.history) {
      if (view.month == state.currentMonth) return view;
    }
    return state.view;
  }

  /// Le rang dans la liste d'où l'on vient ; un agent ouvert par un lien, hors
  /// du filtre, prend son rang dans la liste entière.
  PayrollRecordRank _rank(
    List<PayrollStaffAccount> accounts,
    PayrollState state,
    String agent,
  ) {
    int indexIn(List<PayrollStaffAccount> list) => list.indexWhere(
      (a) => a.staffMemberId.toLowerCase() == agent.toLowerCase(),
    );
    var list = _query.apply(accounts, state.snapshot);
    if (indexIn(list) < 0) list = accounts;
    final index = indexIn(list);
    VoidCallback? go(int target) =>
        index < 0 || target < 0 || target >= list.length
        ? null
        : () => _open(list[target].staffMemberId);
    return (
      index: index < 0 ? 0 : index,
      count: index < 0 ? 1 : list.length,
      previous: go(index - 1),
      next: go(index + 1),
    );
  }
}
