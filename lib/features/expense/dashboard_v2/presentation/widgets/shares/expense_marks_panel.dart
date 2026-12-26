import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/helpers/expense_overview_labels.dart';
import 'package:school_app_flutter/core/components/charts/chart_entrance.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_overview_money.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/widgets/common/expense_overview_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les repères : comment l'argent sort, et en combien de temps.
class ExpenseMarksPanel extends StatelessWidget {
  final ExpenseOverviewBenchmarks marks;

  const ExpenseMarksPanel({super.key, required this.marks});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final salaries = marks.salariesSharePercent ?? const {};
    return ExpenseOverviewPanel(
      icon: Icons.auto_awesome_outlined,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.depFilterOn,
      title: l10n.depTdbMarks,
      subtitle: l10n.depTdbMarksHint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Split(
            start: l10n.depTdbByDeclaration,
            end: l10n.depTdbByValidation,
            startValue: l10n.depTdbCount(marks.declarationCount),
            endValue: l10n.depTdbCount(marks.authorizationCount),
            percent: marks.declarationSharePercent,
            empty: marks.declarationCount + marks.authorizationCount == 0,
          ),
          const SizedBox(height: AppSpacing.sm),
          _line(
            Icons.approval_outlined,
            AppColors.finDashPointOcre,
            AppColors.finDashPointOcreSoft,
            l10n.depTdbVisaed,
            '${marks.visaedCount} / ${marks.declarationCount}',
          ),
          _line(
            Icons.schedule,
            AppColors.bleuArdoise,
            AppColors.depFilterOn,
            l10n.depTdbRequestDelay,
            ExpenseOverviewLabels.delay(context, marks.requestToDecisionDays),
          ),
          _line(
            Icons.check_circle_outline,
            AppColors.feeStatusPaid,
            AppColors.finDashPaidFill,
            l10n.depTdbPaymentDelay,
            ExpenseOverviewLabels.delay(context, marks.approvalToPaymentDays),
          ),
          for (final e in salaries.entries)
            if (e.value > 0) ...[
              const SizedBox(height: AppSpacing.sm),
              _Split(
                start: l10n.depTdbSalaries,
                end: l10n.depTdbOthers(
                  ExpenseOverviewLabels.inline(l10n, e.key),
                ),
                startValue: l10n.depTdbPercent(e.value),
                endValue: l10n.depTdbPercent(100 - e.value),
                percent: e.value,
                empty: false,
              ),
            ],
        ],
      ),
    );
  }

  Widget _line(
    IconData icon,
    Color ink,
    Color soft,
    String label,
    String value,
  ) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.tight),
      child: Row(
        children: [
          Container(
            width: AppDimensions.depTdbMarkIcon,
            height: AppDimensions.depTdbMarkIcon,
            decoration: BoxDecoration(
              color: soft,
              borderRadius: AppRadius.brMd,
            ),
            child: Icon(icon, size: AppDimensions.depRowActionIcon, color: ink),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              label,
              style: AppTypography.depControl.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            value,
            style: AppTypography.depTdbTitle.copyWith(
              color: AppColors.financeInk,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Une part contre l'autre, sur une seule barre.
class _Split extends StatelessWidget {
  final String start;
  final String end;
  final String startValue;
  final String endValue;
  final int percent;
  final bool empty;

  const _Split({
    required this.start,
    required this.end,
    required this.startValue,
    required this.endValue,
    required this.percent,
    required this.empty,
  });

  @override
  Widget build(BuildContext context) {
    final label = AppTypography.depControl.copyWith(
      color: AppColors.textSecondary,
    );
    final value = AppTypography.depControl.copyWith(
      fontSize: 13,
      color: AppColors.financeInk,
      fontWeight: FontWeight.w700,
    );
    Widget row(String a, String b, TextStyle style) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(a, style: style)),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(b, textAlign: TextAlign.end, style: style),
        ),
      ],
    );
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          row(start, end, label),
          const SizedBox(height: AppSpacing.xs),
          ChartEntrance(
            builder: (context, motion) => ClipRRect(
              borderRadius: AppRadius.brPill,
              child: LinearProgressIndicator(
                value: empty ? 0 : motion.lerpValue(percent / 100),
                minHeight: AppDimensions.depTdbSplitBar,
                color: AppColors.terreCuite,
                backgroundColor: empty
                    ? AppColors.depDayTrack
                    : AppColors.bleuArdoise,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          row(startValue, endValue, value),
        ],
      ),
    );
  }
}
