import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_disclosure.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/queue_v2/domain/expense_queue_v2_day.dart';
import 'package:school_app_flutter/features/expense/queue_v2/domain/expense_queue_v2_view.dart';
import 'package:school_app_flutter/features/expense/queue_v2/presentation/bloc/expense_queue_v2_state.dart';
import 'package:school_app_flutter/features/expense/queue_v2/presentation/widgets/expense_queue_leave.dart';
import 'package:school_app_flutter/features/expense/queue_v2/presentation/widgets/expense_queue_row.dart';
import 'package:school_app_flutter/features/expense/queue_v2/presentation/widgets/expense_queue_scope.dart';
import 'package:school_app_flutter/features/expense/queue_v2/presentation/widgets/expense_visa_card.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_register_labels.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/list/expense_day_header_frame.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/list/expense_days_panel.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc D : les jours, le premier ouvert ; des lignes à trancher, ou des
/// cartes à viser.
class ExpenseQueueDayList extends StatelessWidget {
  final ExpenseQueueV2State state;
  final ExpenseQueueScope scope;
  final ExpenseVoucherReader? loadVoucher;

  /// Le tri et le lot, dans le cadre des jours.
  final Widget? header;
  final ValueChanged<ExpenseQueueV2Day> onToggleDay;
  final VoidCallback onToggleAll;
  final ValueChanged<ExpenseQueueV2Day> onSelectDay;
  final ValueChanged<int> onPage;

  const ExpenseQueueDayList({
    super.key,
    required this.state,
    required this.scope,
    required this.loadVoucher,
    this.header,
    required this.onToggleDay,
    required this.onToggleAll,
    required this.onSelectDay,
    required this.onPage,
  });

  bool get _requests => state.question.tab == ExpenseQueueTab.requests;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final days = state.days;
    return ExpenseDaysPanel(
      header: header,
      total: state.view.days.length,
      hint: [
        _requests ? l10n.depValHintRequests : l10n.depValHintVisa,
        if (state.question.oldestFirst) l10n.depValHintOldest,
      ].join(' · '),
      everyDayOpen: state.everyDayOpen,
      onToggleAll: onToggleAll,
      page: state.page,
      pageCount: state.view.pageCount,
      daysPerPage: ExpenseQueueV2View.daysPerPage,
      onPage: onPage,
      days: [for (final day in days) day.day],
      dayBuilder: (i, wide) => _day(l10n, days[i], wide),
    );
  }

  Widget _day(AppLocalizations l10n, ExpenseQueueV2Day day, bool wide) {
    final open = state.isOpen(day);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExpenseDayHeaderFrame(
          day: day.day,
          count: day.expenses.length,
          typeIds: day.typeIds,
          types: scope.types,
          open: open,
          onToggle: () => onToggleDay(day),
          tappable: _requests && scope.canDecide,
          middle: _middle(l10n, day),
          amounts: Text(
            ExpenseRegisterLabels.tallies(day.totals),
            style: AppTypography.resultsBannerControl.copyWith(
              color: AppColors.financeInk,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        EteeloDisclosure(
          open: open,
          child: _requests ? _rows(day, wide) : _cards(day, wide),
        ),
      ],
    );
  }

  Widget _middle(AppLocalizations l10n, ExpenseQueueV2Day day) {
    final selected = state.isDaySelected(day);
    return Wrap(
      spacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (_requests && day.lateCount > 0) _Late(count: day.lateCount),
        if (_requests && scope.canDecide)
          TextButton.icon(
            onPressed: () => onSelectDay(day),
            style: TextButton.styleFrom(
              minimumSize: const Size(0, AppDimensions.minTouchTarget),
              foregroundColor: AppColors.bleuArdoise,
              visualDensity: VisualDensity.standard,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              textStyle: AppTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            icon: Icon(
              selected ? Icons.close_rounded : Icons.check_rounded,
              size: AppDimensions.expenseStatusIconSizeSmall,
            ),
            label: Text(
              selected ? l10n.depValUnselectDay : l10n.depValSelectDay,
            ),
          ),
      ],
    );
  }

  static Duration _stagger(Duration step, int i) =>
      step * (i < AppMotion.rowCascadeCap ? i : AppMotion.rowCascadeCap);

  Widget _rows(ExpenseQueueV2Day day, bool wide) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, expense) in day.expenses.indexed)
        EtRiseIn(
          key: ValueKey(expense.id),
          delay: _stagger(AppMotion.rowStagger, i),
          duration: AppMotion.slideIn,
          offset: const Offset(0, AppDimensions.depRowDrop),
          child: ExpenseQueueLeave(
            gesture: scope.leaving[expense.id],
            sending: scope.sending.contains(expense.id),
            child: ExpenseQueueRow(expense: expense, scope: scope, wide: wide),
          ),
        ),
    ],
  );

  /// Deux colonnes dès que chaque carte garde 440 (R8).
  Widget _cards(ExpenseQueueV2Day day, bool wide) => Container(
    width: double.infinity,
    color: AppColors.rtbGroupSurface,
    child: Padding(
      padding: EdgeInsets.all(wide ? AppSpacing.gridGap : AppSpacing.sm),
      child: LayoutBuilder(
        builder: (context, box) {
          final two =
              box.maxWidth >= 2 * AppDimensions.depVisaCardMin + AppSpacing.md;
          final width = two ? (box.maxWidth - AppSpacing.md) / 2 : box.maxWidth;
          return Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              for (final (i, expense) in day.expenses.indexed)
                SizedBox(
                  key: ValueKey(expense.id),
                  width: width,
                  child: EtRiseIn(
                    delay: _stagger(AppMotion.resultStagger, i),
                    duration: AppMotion.slideIn,
                    offset: const Offset(0, AppDimensions.depRowDrop),
                    child: ExpenseQueueLeave(
                      gesture: scope.leaving[expense.id],
                      sending: scope.sending.contains(expense.id),
                      child: ExpenseVisaCard(
                        expense: expense,
                        scope: scope,
                        loadVoucher: loadVoucher,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    ),
  );
}

class _Late extends StatelessWidget {
  final int count;

  const _Late({required this.count});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: AppColors.feeStatusDueSoft,
      borderRadius: AppRadius.brPill,
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs / 2,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: AppDimensions.expenseStatusIconSizeSmall,
            color: AppColors.feeStatusDue,
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            AppLocalizations.of(context)!.depValLateCount(count),
            style: AppTypography.depMicro.copyWith(
              height: 1.2,
              color: AppColors.feeStatusDue,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}
