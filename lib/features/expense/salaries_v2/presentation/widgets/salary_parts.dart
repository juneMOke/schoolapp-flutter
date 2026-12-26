import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_settlement.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/common/payroll_settlement_pill.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/avatars/person_sync_avatar.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_order.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/helpers/salary_labels.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'état d'un ordre, au voile de sa couleur.
class SalaryStatusPill extends StatelessWidget {
  final SalaryOrderStatus status;

  const SalaryStatusPill({super.key, required this.status});

  static Color inkOf(SalaryOrderStatus status) => switch (status) {
    SalaryOrderStatus.awaitingHr => AppColors.textSecondary,
    SalaryOrderStatus.toPay => AppColors.feeStatusPartialInk,
    SalaryOrderStatus.ongoing => AppColors.bleuArdoise,
    SalaryOrderStatus.paid => AppColors.feeStatusPaid,
  };

  @override
  Widget build(BuildContext context) => _Pill(
    icon: switch (status) {
      SalaryOrderStatus.awaitingHr => Icons.schedule,
      SalaryOrderStatus.toPay => Icons.receipt_long_outlined,
      SalaryOrderStatus.ongoing => Icons.sync_rounded,
      SalaryOrderStatus.paid => Icons.check_circle_outline,
    },
    label: SalaryLabels.orderStatus(AppLocalizations.of(context)!, status),
    ink: inkOf(status),
    soft: switch (status) {
      SalaryOrderStatus.awaitingHr => AppColors.depDayTrack,
      SalaryOrderStatus.toPay => AppColors.feeStatusPartialSoft,
      SalaryOrderStatus.ongoing => AppColors.depFilterOn,
      SalaryOrderStatus.paid => AppColors.feeStatusPaidSoft,
    },
  );
}

/// Où en est un agent, avec son signe.
class SalarySettlementPill extends StatelessWidget {
  final PayrollSettlementStatus status;

  const SalarySettlementPill({super.key, required this.status});

  static IconData iconOf(PayrollSettlementStatus status) => switch (status) {
    PayrollSettlementStatus.unpaid => Icons.highlight_off_rounded,
    PayrollSettlementStatus.partial => Icons.schedule,
    PayrollSettlementStatus.deferred => Icons.event_repeat_outlined,
    PayrollSettlementStatus.settled => Icons.check_circle_outline,
    PayrollSettlementStatus.nothingToPay => Icons.remove_circle_outline,
  };

  @override
  Widget build(BuildContext context) {
    final tone = PayrollSettlementPill.toneOf(status);
    return _Pill(
      icon: iconOf(status),
      label: PayrollSettlementPill.labelOf(
        AppLocalizations.of(context)!,
        status,
      ),
      ink: tone.ink,
      soft: tone.soft,
    );
  }
}

/// Par où l'argent passe : caisse, opérateur, banque.
class SalaryModePill extends StatelessWidget {
  final PayoutMode mode;
  final String? label;

  const SalaryModePill({super.key, required this.mode, this.label});

  @override
  Widget build(BuildContext context) => _Pill(
    icon: SalaryLabels.modeIcon(mode),
    label: label ?? PayrollLabels.mode(AppLocalizations.of(context)!, mode),
    ink: SalaryLabels.modeInk(mode),
    soft: SalaryLabels.modeSoft(mode),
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
    decoration: BoxDecoration(
      color: soft,
      borderRadius: AppRadius.brPill,
      border: Border.all(color: ink.withValues(alpha: 0.25)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: AppDimensions.detailMiniIconSize, color: ink),
        const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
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

/// L'avatar d'un agent, avec son point d'envoi s'il y en a un à dire.
class SalaryAvatar extends StatelessWidget {
  final StaffMember? member;
  final String id;
  final RecordSyncState? sync;

  const SalaryAvatar({
    super.key,
    required this.member,
    required this.id,
    this.sync,
  });

  @override
  Widget build(BuildContext context) {
    final first = member?.firstName ?? '';
    final last = member?.lastName ?? '?';
    return switch (sync) {
      final sync? => PersonSyncAvatar(
        firstName: first,
        lastName: last,
        personId: id,
        sync: sync,
        size: AvatarSize.md,
      ),
      null => PersonAvatar(firstName: first, lastName: last, personId: id),
    };
  }
}

/// La répartition du net par mode : une barre et sa légende.
class SalaryShareBar extends StatelessWidget {
  final Map<PayoutMode, int> shares;

  const SalaryShareBar({super.key, required this.shares});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final shown = [
      for (final e in shares.entries)
        if (e.value > 0) e,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: AppRadius.brPill,
          child: SizedBox(
            height: AppDimensions.depSalaryBar,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final e in shown)
                  Expanded(
                    flex: e.value,
                    child: ColoredBox(color: SalaryLabels.modeInk(e.key)),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            for (final e in shown)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: AppDimensions.depStatusDot,
                    height: AppDimensions.depStatusDot,
                    decoration: BoxDecoration(
                      color: SalaryLabels.modeInk(e.key),
                      borderRadius: BorderRadius.circular(AppSpacing.xs / 2),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    l10n.depSalShare(PayrollLabels.mode(l10n, e.key), e.value),
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}
