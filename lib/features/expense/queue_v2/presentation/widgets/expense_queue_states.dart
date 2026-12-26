import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/queue_v2/domain/expense_queue_v2_view.dart';
import 'package:school_app_flutter/features/expense/queue_v2/presentation/bloc/expense_queue_v2_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le fantôme de la file au premier chargement.
class ExpenseQueueLoading extends StatelessWidget {
  const ExpenseQueueLoading({super.key});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ResultsPanel.decoration(),
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: EteeloListSkeleton(
        rowCount: 6,
        showAvatar: false,
        semanticsLabel: AppLocalizations.of(context)!.depValLoading,
      ),
    ),
  );
}

/// Rien à trancher, tout est visé, ou rien dans la liste choisie.
class ExpenseQueueEmpty extends StatelessWidget {
  final ExpenseQueueV2State state;

  const ExpenseQueueEmpty({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final toPay = state.view.toPay.count;
    final (icon, title, hint) = switch ((
      state.question.tab,
      state.question.visa,
    )) {
      (ExpenseQueueTab.requests, _) => (
        Icons.done_all_rounded,
        l10n.expenseQueueEmptyTitle,
        toPay == 0
            ? l10n.expenseQueueEmptyMessage
            : l10n.depValEmptyToPay(toPay),
      ),
      (_, ExpenseVisaList.toVisa) => (
        Icons.approval_outlined,
        l10n.depValEmptyVisa,
        l10n.depValEmptyVisaHint,
      ),
      (_, ExpenseVisaList.visaed) => (
        Icons.check_circle_outline,
        l10n.depValEmptyVisaed,
        l10n.depValEmptyHint,
      ),
      (_, ExpenseVisaList.flagged) => (
        Icons.warning_amber_rounded,
        l10n.depValEmptyFlagged,
        l10n.depValEmptyHint,
      ),
    };
    return EteeloEmptyResult(
      medallionIcon: icon,
      label: title,
      description: hint,
    );
  }
}

/// Ce compte ne décide pas ; il le lit, et sait ce qu'il peut encore faire.
class ExpenseQueueReadOnlyNote extends StatelessWidget {
  final String text;

  const ExpenseQueueReadOnlyNote({super.key, required this.text});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: AppColors.feeStatusPartialSoft,
      borderRadius: AppRadius.brMd,
      border: Border.all(color: AppColors.feeStatusPartialBorder),
    ),
    child: Row(
      children: [
        const Icon(
          Icons.lock_outline,
          size: AppDimensions.kubaBannerActionIcon,
          color: AppColors.feeStatusPartialInk,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            text,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    ),
  );
}
