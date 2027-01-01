import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_row_motion.dart';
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

  /// La première ligne : un filet plein la sépare de la barre ; les
  /// suivantes, des pointillés.
  final bool first;
  final Color? flash;
  final Object? flashTrigger;

  /// Carte étroite (téléphone, texte agrandi) : la pastille passe sous le
  /// libellé plutôt que de pousser le montant hors de la carte.
  final bool stacked;

  const AccountInstallmentRow({
    super.key,
    required this.installment,
    required this.label,
    required this.today,
    required this.first,
    this.flash,
    this.flashTrigger,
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
      InstallmentStatus.partial => l10n.finBillAccountStatePartialOf(
        AccountText.money(installment.paidCents, installment.currency),
      ),
      InstallmentStatus.toSettle => l10n.finBillAccountStateToSettle,
      InstallmentStatus.upcoming => l10n.finBillAccountStateUpcoming,
    };
    final icon = switch (status) {
      InstallmentStatus.paid => Icons.check,
      InstallmentStatus.partial => Icons.schedule,
      InstallmentStatus.toSettle => Icons.error_outline,
      InstallmentStatus.upcoming => Icons.event_outlined,
    };
    final pillBox = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs / 4,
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
    final row = ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: AppDimensions.finBillInstallmentRow,
      ),
      child: Row(
        children: [
          Container(
            width: AppDimensions.finBillStateSquare,
            height: AppDimensions.finBillStateSquare,
            decoration: BoxDecoration(
              color: soft,
              borderRadius: BorderRadius.circular(
                AppDimensions.finDashPillDotRadius * 3,
              ),
            ),
            child: Icon(
              icon,
              size: AppTypography.bodySmall.fontSize,
              color: ink,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: stacked
                ? Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.xs,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        labelText,
                        const SizedBox(height: AppSpacing.xs / 2),
                        pillBox,
                      ],
                    ),
                  )
                : labelText,
          ),
          if (!stacked) pillBox else const SizedBox(width: AppSpacing.sm),
          // Les pastilles s'alignent d'une ligne à l'autre : le montant garde
          // sa colonne.
          ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: stacked ? 0 : AppDimensions.finBillInstallmentAmount,
            ),
            child: Text(
              AccountText.money(
                installment.expectedCents,
                installment.currency,
              ),
              textAlign: TextAlign.end,
              style: AppTypography.finance.copyWith(
                color: AppColors.financeInk,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
    return EteeloRowFlash(
      color: flash,
      trigger: flashTrigger,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Rule(dashed: !first),
          row,
        ],
      ),
    );
  }
}

class _Rule extends StatelessWidget {
  final bool dashed;

  const _Rule({required this.dashed});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 1,
    child: dashed
        ? const CustomPaint(painter: _DashPainter())
        : const ColoredBox(color: AppColors.finBillLine),
  );
}

class _DashPainter extends CustomPainter {
  const _DashPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.finBillCardBorder;
    const dash = AppSpacing.xs;
    for (var x = 0.0; x < size.width; x += dash * 1.5) {
      canvas.drawRect(Rect.fromLTWH(x, 0, dash, 1), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => false;
}
