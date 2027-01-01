import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/debounced_search_field.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_disclosure.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/common/hr_segments.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payments_question.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/bloc/payroll_payments_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les lectures et les filtres (R3, R4), et la recherche (R5). « Déclaration »
/// déplie la vérification.
class PaymentsFilters extends StatelessWidget {
  final PayrollPaymentsState state;
  final PayrollPaymentsCubit cubit;
  final int paymentCount;
  final int agentCount;

  const PaymentsFilters({
    super.key,
    required this.state,
    required this.cubit,
    required this.paymentCount,
    required this.agentCount,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final question = state.question;
    final payments = question.view == PayrollPaymentsView.payments;
    final declarations = state.overview
        .inPeriod(question.month)
        .where((e) => e.payment?.isDeclaration ?? false)
        .length;
    return LayoutBuilder(
      builder: (context, box) {
        final narrow = box.maxWidth < AppBreakpoints.dataTableCardsMax;
        return Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _view(l10n),
                if (payments) ...[
                  _kind(l10n),
                  _status(l10n),
                  _circuit(l10n, declarations),
                  if (question.circuit == PayrollCircuitKind.declaration)
                    EteeloDisclosure(open: true, child: _review(l10n)),
                ],
              ],
            ),
            SizedBox(
              width: narrow ? box.maxWidth : AppDimensions.paySearchWidth,
              child: DebouncedSearchField(
                key: ValueKey(question.view),
                query: question.search,
                label: payments
                    ? l10n.payrollPaymentsSearch
                    : l10n.payrollPaymentsSearchAgent,
                hint: payments
                    ? l10n.payrollPaymentsSearch
                    : l10n.payrollPaymentsSearchAgent,
                hideLabel: true,
                onChanged: cubit.setSearch,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _view(AppLocalizations l10n) => HrSegments<PayrollPaymentsView>(
    semanticsLabel: l10n.payrollPaymentsViewLabel,
    selected: state.question.view,
    onSelected: (view) =>
        cubit.ask(state.question.copyWith(view: view, search: '')),
    options: [
      (
        value: PayrollPaymentsView.payments,
        label: l10n.payrollPaymentsViewPayments,
        dot: null,
        count: paymentCount,
      ),
      (
        value: PayrollPaymentsView.agents,
        label: l10n.payrollPaymentsViewAgents,
        dot: null,
        count: agentCount,
      ),
    ],
  );

  Widget _kind(AppLocalizations l10n) => HrSegments<PayrollPaymentKind?>(
    semanticsLabel: l10n.payrollPaymentsKindLabel,
    selected: state.question.kind,
    onSelected: (kind) => cubit.ask(state.question.copyWith(kind: () => kind)),
    options: [
      (value: null, label: l10n.payrollPaymentsAll, dot: null, count: null),
      (
        value: PayrollPaymentKind.salaries,
        label: l10n.payrollPaymentsKindSalaries,
        dot: AppColors.vertSavane,
        count: null,
      ),
      (
        value: PayrollPaymentKind.arrears,
        label: l10n.payrollPaymentsKindArrears,
        dot: AppColors.error,
        count: null,
      ),
    ],
  );

  Widget _status(AppLocalizations l10n) => HrSegments<PayrollPaymentsStatus>(
    semanticsLabel: l10n.payrollPaymentsStatusLabel,
    selected: state.question.status,
    onSelected: (status) => cubit.ask(state.question.copyWith(status: status)),
    options: [
      for (final (value, label, dot) in [
        (PayrollPaymentsStatus.all, l10n.payrollPaymentsAll, null),
        (
          PayrollPaymentsStatus.ongoing,
          l10n.payrollPaymentsStatusOngoing,
          AppColors.gestureWarn,
        ),
        (
          PayrollPaymentsStatus.toApprove,
          l10n.payrollPaymentsTileToApprove,
          null,
        ),
        (PayrollPaymentsStatus.toPay, l10n.payrollPaymentsStatusToPay, null),
        (
          PayrollPaymentsStatus.paid,
          l10n.payrollPaymentsStatusPaid,
          AppColors.vertSavane,
        ),
      ])
        (value: value, label: label, dot: dot, count: null),
    ],
  );

  Widget _circuit(AppLocalizations l10n, int declarations) =>
      HrSegments<PayrollCircuitKind?>(
        semanticsLabel: l10n.payrollPaymentsCircuitLabel,
        selected: state.question.circuit,
        onSelected: (circuit) =>
            cubit.ask(state.question.copyWith(circuit: () => circuit)),
        options: [
          (
            value: null,
            label: l10n.payrollPaymentsAllCircuits,
            dot: null,
            count: null,
          ),
          (
            value: PayrollCircuitKind.validation,
            label: l10n.payrollPaymentsCircuitValidation,
            dot: AppColors.bleuProfond,
            count: null,
          ),
          (
            value: PayrollCircuitKind.declaration,
            label: l10n.payrollPaymentsCircuitDeclaration,
            dot: AppColors.terreCuite,
            count: declarations == 0 ? null : declarations,
          ),
        ],
      );

  Widget _review(AppLocalizations l10n) => HrSegments<PayrollReviewStatus?>(
    semanticsLabel: l10n.payrollPaymentsReviewLabel,
    selected: state.question.review,
    onSelected: (review) =>
        cubit.ask(state.question.copyWith(review: () => review)),
    options: [
      (
        value: null,
        label: l10n.payrollPaymentsAllReviews,
        dot: null,
        count: null,
      ),
      (
        value: PayrollReviewStatus.toReview,
        label: l10n.payrollPaymentsTileToReview,
        dot: AppColors.gestureWarn,
        count: null,
      ),
      (
        value: PayrollReviewStatus.conform,
        label: l10n.payrollPaymentsReviewConform,
        dot: AppColors.vertSavane,
        count: null,
      ),
      (
        value: PayrollReviewStatus.flagged,
        label: l10n.payrollPaymentsReviewFlagged,
        dot: AppColors.error,
        count: null,
      ),
    ],
  );
}
