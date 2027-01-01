import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_action.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_overtitle.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_pill.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/presentation/widgets/presence_day_banner_parts.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/staff_pay_profile.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/v2/payroll_hero.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/v2/payroll_person_cell.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/common/staff_avatar.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/common/staff_contract_badge.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le rang d'un dossier dans la liste d'où il vient, et ses voisins.
typedef PayrollRecordRank = ({
  int index,
  int count,
  VoidCallback? previous,
  VoidCallback? next,
});

/// Le bandeau d'un dossier : retour et voisins, qui est l'agent et comment on
/// le paie, puis ses quatre chiffres.
class PayrollRecordHero extends StatelessWidget {
  final double width;
  final StaffMember? member;
  final String staffMemberId;
  final StaffContractKind? contractKind;
  final StaffPayProfile? profile;
  final PayrollRecordRank rank;
  final VoidCallback onBack;
  final List<PayrollHeroTile> tiles;

  /// `null` : le compte ne modifie pas le profil de paie.
  final VoidCallback? onEditProfile;

  const PayrollRecordHero({
    super.key,
    required this.width,
    required this.member,
    required this.staffMemberId,
    required this.contractKind,
    required this.profile,
    required this.rank,
    required this.onBack,
    required this.tiles,
    this.onEditProfile,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final payout = _payout(l10n);
    final beside = width >= AppBreakpoints.payrollAgentTilesInRowMin;
    return KubaBanner(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _navigation(l10n),
          const SizedBox(height: AppSpacing.md),
          if (beside)
            Row(
              spacing: AppSpacing.lg,
              children: [
                Expanded(child: _identity(l10n)),
                Flexible(child: payout),
              ],
            )
          else ...[
            _identity(l10n),
            const SizedBox(height: AppSpacing.md),
            Align(alignment: AlignmentDirectional.centerStart, child: payout),
          ],
          const SizedBox(height: AppSpacing.lg),
          PayrollHeroTiles(tiles: tiles, width: width),
        ],
      ),
    );
  }

  Widget _navigation(AppLocalizations l10n) => Wrap(
    spacing: AppSpacing.md,
    runSpacing: AppSpacing.sm,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      KubaBannerAction(
        label: l10n.payrollRecordBack,
        icon: Icons.arrow_back,
        onPressed: onBack,
        fill: AppColors.surfaceRaised,
        ink: AppColors.bleuProfond,
        corners: AppRadius.brMd,
      ),
      if (rank.count > 0) ...[
        Text(
          l10n.payrollPayslipPosition(rank.index + 1, rank.count),
          style: PayrollHero.factStyle,
        ),
        PresenceBannerButton(
          icon: Icons.chevron_left,
          tooltip: l10n.payrollAgentPrevious,
          onPressed: rank.previous,
        ),
        PresenceBannerButton(
          icon: Icons.chevron_right,
          tooltip: l10n.payrollAgentNext,
          onPressed: rank.next,
        ),
      ],
    ],
  );

  Widget _identity(AppLocalizations l10n) {
    final member = this.member;
    final job = member?.jobTitle?.trim() ?? '';
    final number = member?.staffNumber?.trim() ?? '';
    return Row(
      children: [
        if (member != null) ...[
          StaffAvatar(
            member: member,
            sync: member.syncState,
            size: AppDimensions.payrollAgentAvatar,
          ),
          const SizedBox(width: AppSpacing.md),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              KubaBannerOvertitle(l10n.payrollAgentEyebrow),
              Semantics(
                header: true,
                child: Text.rich(
                  PayrollPersonCell.nameSpan(
                    member,
                    staffMemberId,
                    style: AppTypography.serifTitle.copyWith(
                      color: AppColors.kubaBannerOn,
                      fontSize: AppTypography.headlineMedium.fontSize,
                    ),
                    given: AppColors.kubaBannerOn,
                  ),
                ),
              ),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (job.isNotEmpty) Text(job, style: PayrollHero.factStyle),
                  StaffContractBadge(kind: contractKind),
                  if (number.isNotEmpty) KubaBannerPill(text: number),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _payout(AppLocalizations l10n) {
    final profile = this.profile;
    final (icon, detail) = switch (profile?.preferredMode) {
      PayoutMode.mobileMoney => (
        Icons.smartphone_rounded,
        [
          if (profile?.operator case final op?)
            PayrollLabels.operator(l10n, op),
          ?profile?.payoutPhone,
        ].join(' · '),
      ),
      PayoutMode.bank => (
        Icons.account_balance_outlined,
        [?profile?.bankName, ?profile?.bankAccount].join(' · '),
      ),
      _ => (Icons.payments_outlined, l10n.payrollAgentPayoutCash),
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.kubaBannerTile,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.calendarBannerTileBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.md,
        children: [
          Icon(icon, color: AppColors.orDoux),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.payrollRecordUsualPayout,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.kubaBannerOnMuted,
                  ),
                ),
                Text(
                  detail.isEmpty ? l10n.payrollNoValue : detail,
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.kubaBannerOn,
                  ),
                ),
              ],
            ),
          ),
          if (onEditProfile case final onEdit?)
            IconButton(
              tooltip: l10n.payrollAgentEditProfile,
              onPressed: onEdit,
              color: AppColors.kubaBannerOn,
              icon: const Icon(Icons.edit_outlined, size: AppSpacing.lg),
            ),
        ],
      ),
    );
  }
}
