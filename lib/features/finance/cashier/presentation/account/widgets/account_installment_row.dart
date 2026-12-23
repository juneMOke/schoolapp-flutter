import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/helpers/account_text.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/helpers/account_tones.dart';
import 'package:school_app_flutter/features/finance/domain/rules/installment_standing.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une tranche d'une carte de frais : l'icône d'état, « Tranche 1 · 1er
/// sept. », la pastille (Payée, Acompte, À régler, À venir) et le montant.
class AccountInstallmentRow extends StatelessWidget {
  final AccountInstallment installment;
  final String label;
  final DateTime today;
  final bool divider;

  /// Carte étroite (téléphone, texte agrandi) : la pastille passe sous le
  /// libellé plutôt que de pousser le montant hors de la carte.
  final bool stacked;

  const AccountInstallmentRow({
    super.key,
    required this.installment,
    required this.label,
    required this.today,
    required this.divider,
    this.stacked = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final status = InstallmentStanding.statusOf(installment.facts, today);
    final (ink, soft) = AccountTones.installment(status);
    final day = AccountText.dayOf(installment.dueAt);
    final when = day == null
        ? l10n.finBillAccountNoDueDate
        : AccountText.shortDay(day, l10n);
    final pill = switch (status) {
      InstallmentStatus.paid => l10n.finBillAccountStatePaid,
      InstallmentStatus.partial => l10n.finBillAccountStatePartial,
      InstallmentStatus.toSettle => l10n.finBillAccountStateToSettle,
      InstallmentStatus.upcoming => l10n.finBillAccountStateUpcoming,
    };
    final icon = switch (status) {
      InstallmentStatus.paid => Icons.check,
      InstallmentStatus.partial => Icons.timelapse,
      InstallmentStatus.toSettle => Icons.error_outline,
      InstallmentStatus.upcoming => Icons.event_outlined,
    };
    final pillBox = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs / 2,
      ),
      decoration: BoxDecoration(color: soft, borderRadius: AppRadius.brPill),
      child: Text(
        pill,
        style: AppTypography.labelSmall.copyWith(
          color: ink,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
    final labelText = Text.rich(
      TextSpan(
        style: AppTypography.bodySmall.copyWith(
          color: AppColors.financeBodyInk,
        ),
        children: [
          TextSpan(text: '$label · '),
          TextSpan(
            text: when,
            style: const TextStyle(
              color: AppColors.financeInk,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
    return Container(
      constraints: const BoxConstraints(
        minHeight: AppDimensions.minTouchTarget - AppSpacing.sm,
      ),
      decoration: divider
          ? const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            )
          : null,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Container(
            width: AppDimensions.finBillAccountStateIcon,
            height: AppDimensions.finBillAccountStateIcon,
            decoration: BoxDecoration(
              color: soft,
              borderRadius: AppRadius.brSm,
            ),
            child: Icon(
              icon,
              size: AppDimensions.detailMiniIconSize,
              color: ink,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: stacked
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      labelText,
                      const SizedBox(height: AppSpacing.xs / 2),
                      pillBox,
                    ],
                  )
                : labelText,
          ),
          if (!stacked) ...[
            pillBox,
            const SizedBox(width: AppSpacing.md),
          ] else
            const SizedBox(width: AppSpacing.sm),
          Text(
            AccountText.money(installment.expectedCents, installment.currency),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.financeInk,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
