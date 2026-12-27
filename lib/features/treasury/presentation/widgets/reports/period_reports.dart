import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/treasury/presentation/bloc/cash_reports_cubit.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_date_picker.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_failure_text.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/reports/reports_table.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Période » : Du / Au (14 derniers jours par défaut), « Générer le
/// rapport », puis les rapports générés pendant la session.
class PeriodReports extends StatelessWidget {
  final CashReportsState state;
  final DateTime firstDay;
  final DateTime today;
  final bool online;

  const PeriodReports({
    super.key,
    required this.state,
    required this.firstDay,
    required this.today,
    required this.online,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<CashReportsCubit>();
    final localizations = MaterialLocalizations.of(context);
    Future<void> pick(bool isFrom) async {
      final initial = isFrom ? state.customFrom : state.customTo;
      final picked = await showTreasuryDatePicker(
        context,
        initialDate: initial.isBefore(firstDay)
            ? firstDay
            : initial.isAfter(today)
            ? today
            : initial,
        firstDate: firstDay,
        lastDate: today,
      );
      if (picked == null || !context.mounted) return;
      cubit.rangeChanged(
        isFrom ? picked : state.customFrom,
        isFrom ? state.customTo : picked,
      );
    }

    Future<void> generate() async {
      final failure = await cubit.generatePeriod();
      if (failure != null && context.mounted) {
        AppSnackBar.showError(
          context,
          l10n.treasurySaveFailed(l10n.treasuryFailureReason(failure)),
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            EteeloButton.secondary(
              label:
                  '${l10n.treasuryRangeFrom} '
                  '${localizations.formatMediumDate(state.customFrom)}',
              icon: Icons.calendar_today_outlined,
              onPressed: () => pick(true),
              fullWidth: false,
            ),
            EteeloButton.secondary(
              label:
                  '${l10n.treasuryRangeTo} '
                  '${localizations.formatMediumDate(state.customTo)}',
              icon: Icons.calendar_today_outlined,
              onPressed: () => pick(false),
              fullWidth: false,
            ),
            EteeloButton.primary(
              label: l10n.treasuryReportGenerate,
              icon: Icons.add,
              isLoading: state.generating,
              onPressed: !online || state.rangeInvalid || state.generating
                  ? null
                  : generate,
              fullWidth: false,
            ),
          ],
        ),
        if (state.rangeInvalid) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            state.rangeReversed
                ? l10n.treasuryRangeInvalid
                : l10n.treasuryRangeTooLong(CashReportsState.maxPeriodDays),
            style: AppTypography.bodySmall.copyWith(color: AppColors.error),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        if (state.periodReports.isEmpty)
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              borderRadius: AppRadius.brMd,
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                Text(
                  l10n.treasuryReportEmptyTitle,
                  style: AppTypography.titleSmall,
                ),
                Text(
                  l10n.treasuryReportEmptyBody,
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          )
        else
          ReportsTable(
            reports: state.periodReports,
            today: today,
            online: online,
          ),
      ],
    );
  }
}
