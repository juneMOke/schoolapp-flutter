import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_look.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/domain/receipt_sheet_model.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/helpers/receipt_fee_tone.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/widgets/receipt_sheet_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Répartition par frais » : tous les frais réglés dans une seule carte
/// (maquette), chaque montant **dans la devise de son frais** (avenant A7),
/// vert en francs, bleu en dollars.
class ReceiptSheetAllocations extends StatelessWidget {
  final List<ReceiptAllocation> allocations;
  final bool struck;

  const ReceiptSheetAllocations({
    super.key,
    required this.allocations,
    this.struck = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ReceiptSheetCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Head(),
          for (final (i, a) in allocations.indexed)
            _row(a, l10n, first: i == 0, rank: i),
        ],
      ),
    );
  }

  Widget _row(
    ReceiptAllocation a,
    AppLocalizations l10n, {
    required bool first,
    required int rank,
  }) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppDimensions.finReceiptInset,
      vertical: AppSpacing.sm + 1,
    ),
    decoration: BoxDecoration(
      border: first
          ? null
          : const Border(top: BorderSide(color: AppColors.finReceiptRule)),
    ),
    child: Row(
      children: [
        Container(
          width: AppDimensions.finDashDot,
          height: AppDimensions.finDashDot,
          decoration: BoxDecoration(
            color: receiptFeeTone(a.label, rank),
            borderRadius: BorderRadius.circular(
              AppDimensions.finReceiptDotRadius,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                a.label,
                style: AppTypography.finance.copyWith(
                  fontSize: AppTypography.bodySmall.fontSize,
                  fontWeight: FontWeight.w600,
                  color: AppColors.financeInk,
                ),
              ),
              if (_status(a, l10n) case final s?)
                Text(
                  s,
                  style: AppTypography.labelSmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: a.settled == true
                        ? AppColors.finDashFeePaidInk
                        : AppColors.finDashFeePartialInk,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          MoneyFormat.compact(a.amount),
          style: AppTypography.finance.copyWith(
            fontWeight: FontWeight.w700,
            color: struck
                ? AppColors.finDashCancel
                : FinDashLook.ink(a.amount.currency),
            decoration: struck ? TextDecoration.lineThrough : null,
            decorationColor: AppColors.finDashCancel,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    ),
  );

  static String? _status(ReceiptAllocation a, AppLocalizations l10n) =>
      switch (a.settled) {
        true => l10n.finDashSettled,
        false => switch (a.total) {
          final total? => l10n.finDashPartialOn(MoneyFormat.compact(total)),
          null => l10n.finDashPartial,
        },
        null => null,
      };
}

class _Head extends StatelessWidget {
  const _Head();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppDimensions.finReceiptInset,
      vertical: AppSpacing.sm,
    ),
    decoration: const BoxDecoration(
      color: AppColors.finReceiptAllocHead,
      border: Border(bottom: BorderSide(color: AppColors.finReceiptAllocRule)),
    ),
    child: Row(
      children: [
        const Icon(
          Icons.layers_outlined,
          size: AppDimensions.finReceiptButtonIcon,
          color: AppColors.finReceiptAllocIcon,
        ),
        const SizedBox(width: AppSpacing.tight),
        Expanded(
          child: Text(
            AppLocalizations.of(context)!.finDashAllocations,
            style: AppTypography.finance.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.financeInk,
            ),
          ),
        ),
      ],
    ),
  );
}
