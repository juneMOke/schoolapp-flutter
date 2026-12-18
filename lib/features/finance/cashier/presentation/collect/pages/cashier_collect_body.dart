import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_line.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_plan.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/helpers/account_tones.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/widgets/account_breadcrumb.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/widgets/account_states.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/bloc/cashier_collect_cubit.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/bloc/cashier_collect_state.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/helpers/collect_failure_text.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_group_bar.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_header.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_line_card.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_method_panel.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_payer_step.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_step_card.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_summary.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'encaissement (R5-R8) : fil d'Ariane, bandeau, « Que paie le parent ? »,
/// « Qui paie ? » et le récapitulatif — à droite dès 1080, dessous sinon.
class CashierCollectBody extends StatelessWidget {
  final CashierCollectState state;
  final CashierCollectCubit cubit;
  final DateTime today;
  final VoidCallback onClose;
  final VoidCallback onAccount;
  final VoidCallback onSubmit;

  const CashierCollectBody({
    super.key,
    required this.state,
    required this.cubit,
    required this.today,
    required this.onClose,
    required this.onAccount,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final width = MediaQuery.sizeOf(context).width;
    final narrow = width < AppBreakpoints.detailCompactMax;
    final account = state.account;
    final crumb = narrow
        ? const SizedBox.shrink()
        : AccountBreadcrumb(
            levelName: account?.student.levelName,
            student: account?.student,
            onBack: onClose,
            tail: l10n.finCollectCrumb,
            onStudent: onAccount,
          );
    if (account == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          crumb,
          const SizedBox(height: AppSpacing.md),
          if (state.status == CashierCollectStatus.failure)
            AccountErrorState(
              failure: state.failure,
              onRetry: onAccount,
              onBack: onClose,
            )
          else
            const AccountLoadingState(),
        ],
      );
    }
    Color edgeOf(String feeKey) => AccountTones.fee(
      account.fees.indexWhere((f) => f.key == feeKey).clamp(0, 99),
    );
    final plan = state.plan;
    final summary = CollectSummary(
      studentName: PersonNameFormat.full(
        lastName: account.student.lastName,
        surname: account.student.surname,
        firstName: account.student.firstName,
      ),
      plan: plan,
      cash: state.cash,
      method: CollectMethodPanel(
        method: state.method,
        operator: state.operator,
        reference: state.reference,
        onMethod: cubit.setMethod,
        onOperator: cubit.setOperator,
        onReference: cubit.setReference,
      ),
      given: state.method == CollectMethod.cash ? state.given : null,
      onGiven: cubit.setGiven,
      edgeOf: edgeOf,
      blocked: switch (state.block) {
        CollectBlock.nothingChecked => l10n.finCollectNeedOne,
        CollectBlock.badAmount => l10n.finCollectBadAmount,
        CollectBlock.refused => collectFailureText(l10n, state.cashFailure),
        CollectBlock.needReference => l10n.finCollectNeedReference,
        null => null,
      },
      onSubmit: onSubmit,
    );
    final steps = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CollectStepCard(
          number: 1,
          title: l10n.finCollectStep1Title,
          hint: l10n.finCollectStep1Hint,
          child: state.lines.isEmpty
              ? EteeloEmptyResult(label: l10n.finCollectNothing)
              : _lines(context, l10n, plan, edgeOf),
        ),
        const SizedBox(height: AppSpacing.md),
        CollectStepCard(
          number: 2,
          title: l10n.finCollectStep2Title,
          hint: l10n.finCollectStep2Hint,
          child: CollectPayerStep(
            payer: state.payer,
            known: state.knownPayers,
            onChanged: cubit.setPayer,
          ),
        ),
      ],
    );
    final side = width >= AppDimensions.finCollectSideMin;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        crumb,
        if (!narrow) const SizedBox(height: AppSpacing.sm),
        CollectHeader(
          student: account.student,
          rateMicros: state.rateMicros,
          mobileMoney: state.method == CollectMethod.mobileMoney,
          narrow: narrow,
          onClose: onClose,
        ),
        const SizedBox(height: AppSpacing.md),
        if (side)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: steps),
              const SizedBox(width: AppSpacing.md),
              SizedBox(
                width: AppDimensions.finCollectSummaryWidth,
                child: summary,
              ),
            ],
          )
        else ...[
          steps,
          const SizedBox(height: AppSpacing.md),
          summary,
        ],
      ],
    );
  }

  Widget _lines(
    BuildContext context,
    AppLocalizations l10n,
    CollectPlan plan,
    Color Function(String) edgeOf,
  ) => LayoutBuilder(
    builder: (context, c) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final stacked =
          c.maxWidth / scale < AppDimensions.finCollectCardInlineMin;
      Widget card(CollectLine l) => Padding(
        padding: const EdgeInsets.only(top: AppSpacing.sm),
        child: CollectLineCard(
          key: ValueKey(l.installment.chargeId),
          line: l,
          outcome: CollectPlan.outcomeOf(l, state.rateMicros),
          edge: edgeOf(l.fee.key),
          today: today,
          rateMicros: state.method == CollectMethod.mobileMoney
              ? null
              : state.rateMicros,
          stacked: stacked,
          onToggle: () => cubit.toggle(l.installment.chargeId),
          onPayIn: (cur) => cubit.payIn(l.installment.chargeId, cur),
          onTyped: (cents, driver) =>
              cubit.type(l.installment.chargeId, cents, driver: driver),
        ),
      );
      Widget group(bool due, List<CollectLine> lines) {
        final all = lines.every((l) => l.checked);
        return CollectGroupBar(
          late: due,
          title: due ? l10n.finCollectDueGroup : l10n.finCollectUpcomingGroup,
          total: MoneyBag.of([
            for (final l in lines) Money(l.remainingCents, l.feeCurrency),
          ]),
          action: all ? l10n.finCollectUncheckAll : l10n.finCollectCheckAll,
          onAction: () => cubit.setGroup(due: due, checked: !all),
        );
      }

      final due = state.dueLines;
      final upcoming = state.upcomingLines;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (due.isNotEmpty) ...[group(true, due), ...due.map(card)],
          if (due.isNotEmpty && upcoming.isNotEmpty)
            const SizedBox(height: AppSpacing.md),
          if (upcoming.isNotEmpty) ...[
            group(false, upcoming),
            ...upcoming.map(card),
          ],
        ],
      );
    },
  );
}
