import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/reenrollment_info.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Arriéré 120 USD » (rouge doux) ou « À jour » (vert) — R20. Une devise
/// par montant, jamais additionnées entre elles. Ne passe pas à la ligne
/// (§4.7) ; le détail complet est au survol.
class ArrearsBadge extends StatelessWidget {
  final ReenrollmentInfo info;

  const ArrearsBadge({super.key, required this.info});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final owing = [
      for (final m in info.previousBalances.entries)
        if (m.amountInCents > 0) MoneyFormat.format(m),
    ];
    final label = owing.isEmpty
        ? l10n.arrearsUpToDate
        : l10n.arrearsAmount(owing.join(' · '));
    final (ink, soft) = owing.isEmpty
        ? (AppColors.success, AppColors.feeStatusPaidSoft)
        : (AppColors.error, AppColors.feeStatusDueSoft);
    return Tooltip(
      message: label,
      child: _Pill(
        icon: owing.isEmpty ? Icons.check_rounded : Icons.warning_amber_rounded,
        label: label,
        ink: ink,
        soft: soft,
      ),
    );
  }
}

/// « Ajourné · en attente » (R24) : seconde session non tranchée.
class AdjournedBadge extends StatelessWidget {
  const AdjournedBadge({super.key});

  @override
  Widget build(BuildContext context) => _Pill(
    icon: Icons.hourglass_top_rounded,
    label: AppLocalizations.of(context)!.adjournedPending,
    ink: AppColors.warningInk,
    soft: AppColors.feeStatusPartialSoft,
  );
}

class _Pill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color ink;
  final Color soft;

  const _Pill({
    required this.icon,
    required this.label,
    required this.ink,
    required this.soft,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.xs / 2,
    ),
    decoration: BoxDecoration(color: soft, borderRadius: AppRadius.brPill),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: ink),
        const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelSmall.copyWith(
              color: ink,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}
