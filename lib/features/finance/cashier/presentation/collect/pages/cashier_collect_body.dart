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
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_recorder.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_correction_reason.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_origin_card.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_student_step.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/helpers/account_tones.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/widgets/account_breadcrumb.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/widgets/account_states.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/bloc/cashier_collect_cubit.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/bloc/cashier_collect_state.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/helpers/collect_failure_text.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_done_view.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_group_bar.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_header.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_line_card.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_payer_step.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_step_card.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_summary.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'encaissement (R5-R8) : fil d'Ariane, bandeau, « Que paie le parent ? »,
/// « Qui paie ? » et le récapitulatif — à droite dès [AppDimensions.finCollectSideMin] de contenu, dessous sinon.
class CashierCollectBody extends StatelessWidget {
  final CashierCollectState state;
  final CashierCollectCubit cubit;
  final DateTime today;
  final VoidCallback onClose;
  final VoidCallback onAccount;
  final VoidCallback onSubmit;

  /// L'année du compte : la recherche du bon élève s'y tient.
  final String? academicYearId;

  /// Le versement écrit : « Paiement encaissé » remplace la saisie.
  final CollectedPayment? done;

  const CashierCollectBody({
    super.key,
    required this.state,
    required this.cubit,
    required this.today,
    required this.onClose,
    required this.onAccount,
    required this.onSubmit,
    this.academicYearId,
    this.done,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final width = MediaQuery.sizeOf(context).width;
    final narrow = width < AppBreakpoints.detailCompactMax;
    final account = state.account;
    final correction = state.correction;
    final crumb = narrow
        ? const SizedBox.shrink()
        : AccountBreadcrumb(
            levelName: account?.student.levelName,
            student: account?.student,
            onBack: onClose,
            tail: correction == null
                ? l10n.finCollectCrumb
                : l10n.paymentCorrectionCorrectEyebrow,
            onStudent: onAccount,
          );
    if (done case final payment?) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          crumb,
          const SizedBox(height: AppSpacing.sm),
          CollectDoneView(
            payment: payment,
            onBack: onClose,
            corrected: correction != null,
          ),
        ],
      );
    }
    if (account == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          crumb,
          const SizedBox(height: AppSpacing.md),
          if (state.failure is CollectOriginMissingFailure)
            EteeloEmptyResult(
              label: l10n.finCorrectOriginMissing,
              fullWidthCard: true,
            )
          else if (state.status == CashierCollectStatus.failure)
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
      given: state.given,
      onGiven: cubit.setGiven,
      edgeOf: edgeOf,
      blocked: switch (state.block) {
        CollectBlock.nothingChecked => l10n.finCollectNeedOne,
        CollectBlock.badAmount => l10n.finCollectBadAmount,
        CollectBlock.refused => collectFailureText(l10n, state.cashFailure),
        CollectBlock.chooseStudent => l10n.finCorrectChooseStudent,
        CollectBlock.unchanged => l10n.paymentCorrectionNoChange,
        null => null,
      },
      onSubmit: onSubmit,
      correcting: correction != null,
    );
    final steps = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (correction != null) ...[
          CollectOriginCard(correction: correction),
          const SizedBox(height: AppSpacing.md),
          if (correction.reason == PaymentCorrectionReason.wrongStudent) ...[
            CollectStudentStep(
              correction: correction,
              academicYearId: academicYearId ?? '',
              onChanged: cubit.moveTo,
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ],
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

        CollectHeader(
          student: account.student,
          rateMicros: state.rateMicros,
          narrow: narrow,
          onClose: onClose,
          correctedDay: correction == null
              ? null
              : SchoolTime.wallClock(correction.paidAt),
        ),
        const SizedBox(height: AppSpacing.md),
        if (side)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: steps),
              const SizedBox(width: AppDimensions.finCollectGap),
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
          key: ValueKey(l.key),
          line: l,
          outcome: CollectPlan.outcomeOf(l, state.rateMicros),
          edge: edgeOf(l.fee.key),
          today: today,
          rateMicros: state.rateMicros,
          stacked: stacked,
          onToggle: () => cubit.toggle(l.key),
          onPayIn: (cur) => cubit.payIn(l.key, cur),
          onTyped: (cents, driver) => cubit.type(l.key, cents, driver: driver),
        ),
      );
      Widget group(bool due, List<CollectLine> lines) {
        final all = lines.every((l) => l.checked);
        return CollectGroupBar(
          late: due,
          narrow: stacked,
          title: due ? l10n.finCollectDueGroup : l10n.finCollectUpcomingGroup,
          total: MoneyBag.of([
            // « À régler maintenant » ne compte que l'échu.
            for (final l in lines)
              Money(due ? l.dueCents : l.remainingCents, l.feeCurrency),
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
            const SizedBox(height: AppSpacing.lg),
          if (upcoming.isNotEmpty) ...[
            group(false, upcoming),
            ...upcoming.map(card),
          ],
        ],
      );
    },
  );
}
