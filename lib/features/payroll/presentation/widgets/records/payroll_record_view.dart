import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_agent_situation.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_accounts.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_debt_register.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_agent_situations.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_payment_use_cases.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_state.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dialogs/payroll_profile_dialog.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/manual_arrears/payroll_manual_arrears_card.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/records/payroll_record_account_card.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/records/payroll_record_hero.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/records/payroll_record_months.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/records/payroll_record_sheet.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/records/payroll_record_side.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/v2/payroll_hero.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le dossier d'un agent : son bandeau, ses fiches de paie, l'état de son
/// compte, ses arriérés créés à la main, puis la fiche du mois choisi avec ses
/// prêts, ses arriérés et ses cumuls.
///
/// Le mois affiché est celui du [PayrollCubit] : c'est sur lui que portent les
/// éléments variables et le bulletin.
class PayrollRecordView extends StatefulWidget {
  final double width;
  final PayrollState state;
  final PayrollPaymentContext payments;
  final String agentId;

  /// Le mois lu dans l'adresse ; `null` : le mois en cours.
  final String? openingMonth;
  final PayrollRecordTab tab;
  final PayrollRecordRank rank;
  final VoidCallback onBack;

  /// Le mois touché et l'onglet choisi, pour l'adresse.
  final ValueChanged<String> onMonth;
  final ValueChanged<PayrollRecordTab> onTab;

  const PayrollRecordView({
    super.key,
    required this.width,
    required this.state,
    required this.payments,
    required this.agentId,
    required this.rank,
    required this.onBack,
    required this.onMonth,
    required this.onTab,
    this.openingMonth,
    this.tab = PayrollRecordTab.calculation,
  });

  static PayrollAgentSituation situationOf(
    PayrollState state,
    String agentId,
  ) => PayrollAgentSituations.of(
    state.snapshot,
    state.history,
    staffMemberId: agentId,
    year: state.month.substring(0, 4),
    currentMonth: state.currentMonth,
  );

  /// Le mois affiché : celui du cubit s'il porte cet agent, sinon son dernier.
  static PayrollAgentMonth? shownOf(
    PayrollState state,
    PayrollAgentSituation situation,
  ) => situation.monthOf(state.month) ?? situation.months.firstOrNull;

  @override
  State<PayrollRecordView> createState() => _PayrollRecordViewState();
}

class _PayrollRecordViewState extends State<PayrollRecordView> {
  final _sheet = GlobalKey();

  @override
  void initState() {
    super.initState();
    // Chaque dossier s'ouvre sur son mois et en haut de page.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cubit = context.read<PayrollCubit>();
      final opening = widget.openingMonth ?? cubit.state.currentMonth;
      if (cubit.state.month != opening) cubit.showMonth(opening);
      final scroll = Scrollable.maybeOf(context)?.position;
      if (scroll != null && scroll.hasPixels && scroll.pixels > 0) {
        scroll.jumpTo(scroll.minScrollExtent);
      }
    });
  }

  @override
  void didUpdateWidget(PayrollRecordView old) {
    super.didUpdateWidget(old);
    // L'adresse a changé de mois sous l'écran (Précédent).
    if (old.openingMonth == widget.openingMonth) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cubit = context.read<PayrollCubit>();
      final wanted = widget.openingMonth ?? cubit.state.currentMonth;
      if (cubit.state.month != wanted) cubit.showMonth(wanted);
    });
  }

  void _select(String month) {
    context.read<PayrollCubit>().showMonth(month);
    widget.onMonth(month);
    // La fiche est sous le compte : on l'amène à l'écran.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _sheet.currentContext;
      if (target != null && target.mounted) {
        Scrollable.ensureVisible(target, alignment: 0);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = widget.state;
    final ledger = widget.payments.ledger;
    final id = widget.agentId;
    final situation = PayrollRecordView.situationOf(state, id);
    final shown = PayrollRecordView.shownOf(state, situation);
    final canWrite = widget.payments.rights.canWrite;
    if (shown == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          EteeloEmptyResult(
            label: l10n.payrollAgentEmpty,
            description: l10n.payrollAgentEmptyHint,
            medallionIcon: Icons.receipt_long_outlined,
            fullWidthCard: true,
            primaryAction: EteeloButton.primary(
              label: l10n.payrollRecordBack,
              icon: Icons.arrow_back,
              size: EteeloButtonSize.regular,
              onPressed: widget.onBack,
              fullWidth: false,
            ),
          ),
          // L'école peut lui devoir une reprise d'ancien solde sans l'avoir
          // jamais payé ici.
          PayrollManualArrearsCard(
            payments: widget.payments,
            staffMemberId: id,
          ),
        ],
      );
    }
    final owed = {
      for (final currency in ledger.dueCurrencies)
        currency: ?ledger.dueByStaff(currency)[id.toLowerCase()],
    };
    final rows = PayrollAccounts.statementOf(ledger, situation);
    final sheet = KeyedSubtree(
      key: _sheet,
      child: PayrollRecordSheet(
        snapshot: state.snapshot,
        ledger: ledger,
        month: shown,
        tab: widget.tab,
        canWrite: canWrite,
        onTab: widget.onTab,
      ),
    );
    final side = PayrollRecordSide(
      situation: situation,
      state: state,
      payments: widget.payments,
      debtor: PayrollDebtRegister.of(
        ledger,
        currentMonth: state.currentMonth,
      ).debtor(id),
      onSelectMonth: _select,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        PayrollRecordHero(
          width: widget.width,
          member: state.snapshot.member(id),
          staffMemberId: id,
          contractKind: situation.months.first.line.contractKind,
          profile: state.snapshot.profiles[id],
          rank: widget.rank,
          onBack: widget.onBack,
          onEditProfile: canWrite
              ? () => PayrollProfileDialog.edit(context, id)
              : null,
          tiles: _tiles(context, situation, owed),
        ),
        PayrollRecordMonths(
          rows: rows,
          selected: shown.month,
          onSelect: _select,
        ),
        PayrollRecordAccountCard(
          rows: rows,
          situation: situation,
          owed: owed,
          selected: shown.month,
          onSelect: _select,
        ),
        PayrollManualArrearsCard(payments: widget.payments, staffMemberId: id),
        if (widget.width >= AppBreakpoints.payrollRecordSideMin)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.lg,
            children: [
              Expanded(child: sheet),
              SizedBox(
                width: AppDimensions.payrollRecordSideWidth,
                child: side,
              ),
            ],
          )
        else ...[
          sheet,
          side,
        ],
      ],
    );
  }

  List<PayrollHeroTile> _tiles(
    BuildContext context,
    PayrollAgentSituation situation,
    Map<String, int> owed,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final ledger = widget.payments.ledger;
    final id = widget.agentId.toLowerCase();
    final home = situation.months.first.line.currency;
    final loans = situation.loansOutstanding;
    final year = situation.year;
    final received = PayrollAccounts.receivedIn(ledger, widget.agentId, year);
    final dueParts = [
      for (final t in situation.totals)
        PayrollLabels.money(t.netInCents, t.currency),
    ].join(' + ');
    final months = situation.totals.fold(
      0,
      (most, t) => t.months > most ? t.months : most,
    );
    final manual = ledger.book.manualArrears
        .where(
          (a) =>
              a.status == ManualArrearStatus.approved &&
              a.staffMemberIds.any(
                (s) => s.toLowerCase() == id && a.remainingOf(s) > 0,
              ),
        )
        .length;
    final upcoming = situation.upcoming;
    PayrollHeroTile tile(
      IconData icon,
      String label,
      Color accent,
      Map<String, int> amounts,
      String detail,
    ) => PayrollHeroTile(
      icon: icon,
      label: label,
      accent: accent,
      values: PayrollHeroTile.money(
        amounts.isEmpty ? [home] : amounts.keys.toList(),
        (currency) => amounts[currency] ?? 0,
      ),
      detail: detail,
    );
    return [
      tile(
        Icons.schedule_rounded,
        l10n.payrollAgentOwed,
        owed.isEmpty ? AppColors.finDashTileCdf : AppColors.finDashTrendDownInk,
        owed,
        owed.isEmpty
            ? l10n.payrollAgentOwedNone
            : [
                if (situation.unsettledMonths > 0)
                  l10n.payrollAgentOwedMonths(situation.unsettledMonths),
                if (manual > 0) l10n.payrollRecordOwedManual(manual),
              ].join(' · '),
      ),
      tile(
        Icons.volunteer_activism_outlined,
        l10n.payrollAgentLoansTitle,
        AppColors.orDoux,
        loans,
        loans.isEmpty ? l10n.payrollAgentLoansNone : l10n.payrollAgentLoansHint,
      ),
      tile(
        Icons.payments_outlined,
        l10n.payrollAgentPaidYear(year),
        AppColors.finDashTileCdf,
        received,
        situation.totals.isEmpty
            ? l10n.payrollAgentPaidYearNone
            : l10n.payrollAgentPaidYearOf(months, dueParts),
      ),
      if (upcoming != null)
        tile(
          Icons.event_outlined,
          l10n.payrollAgentUpcoming(
            PayrollLabels.month(context, upcoming.month),
          ),
          AppColors.finDashTileUsd,
          {upcoming.line.currency: upcoming.line.netInCents},
          PayrollLabels.phase(l10n, upcoming.phase),
        ),
    ];
  }
}
