import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_row_motion.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_category_key.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/helpers/hr_personnel_labels.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/common/hr_sync_legend.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/file/hr_file_card_frame.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/file/hr_file_identity.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/file/hr_file_sync_pill.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_file_row.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_contract_tone.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/common/staff_avatar.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/common/staff_contract_badge.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/common/staff_dossier_meter.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un agent en carte, à la teinte de son contrat : qui il est, ce qu'il fait,
/// où en sont son dossier et son envoi. La carte entière ouvre la fiche.
class HrFileCard extends StatelessWidget {
  final StaffFileRow row;
  final bool sending;

  /// Un objet neuf fait luire la carte (sa fiche vient de se refermer).
  final Object? flash;
  final VoidCallback onOpen;
  final VoidCallback onResend;

  const HrFileCard({
    super.key,
    required this.row,
    required this.sending,
    required this.onOpen,
    required this.onResend,
    this.flash,
  });

  /// Au-delà, le badge passe sous le nom : à côté, il ne laisserait que
  /// quelques lettres.
  static const double _largeText = 1.15;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tone = StaffContractTone.of(row.kind);
    final large = MediaQuery.textScalerOf(context).scale(1) > _largeText;
    final badge = ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: AppDimensions.hrFileCardBadgeMax,
      ),
      child: StaffContractBadge(kind: row.kind),
    );
    return HrFileCardFrame(
      tone: tone,
      onTap: onOpen,
      builder: (context, hovered) => EteeloRowFlash(
        color: flash == null ? null : AppColors.success,
        trigger: flash,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  _avatar(l10n, tone),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: _identity(large ? badge : null)),
                  if (!large) ...[const SizedBox(width: AppSpacing.sm), badge],
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppDimensions.hrFileCardRoleMin,
                ),
                child: _role(tone),
              ),
              const SizedBox(height: AppSpacing.sm),
              const CustomPaint(
                size: Size(double.infinity, 1),
                painter: DashedLinePainter(color: AppColors.border),
              ),
              const SizedBox(height: AppSpacing.md),
              _foot(l10n, hovered),
            ],
          ),
        ),
      ),
    );
  }

  Widget _avatar(AppLocalizations l10n, StaffContractTone tone) => Semantics(
    label: HrSyncLegend.labelOf(l10n, row.sync),
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: tone.outline,
          width: AppDimensions.hrFileCardRing,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.hrFileCardRing),
        child: StaffAvatar(
          member: row.member,
          sync: row.sync,
          size:
              AppDimensions.hrFileCardAvatar - 4 * AppDimensions.hrFileCardRing,
        ),
      ),
    ),
  );

  Widget _identity(Widget? badge) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        hrFileFamilyName(row.member),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.calendarRowTitle.copyWith(
          color: AppColors.textPrimary,
        ),
      ),
      if (row.member.firstName.trim() case final first when first.isNotEmpty)
        Text(
          first,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      const SizedBox(height: AppSpacing.xs / 2),
      HrFileNumber(member: row.member),
      if (badge != null) ...[const SizedBox(height: AppSpacing.xs), badge],
    ],
  );

  /// « Enseignant de cours · Mathématiques, Physique ».
  Widget _role(StaffContractTone tone) {
    final job = row.member.jobTitle?.trim() ?? '';
    final branches = row.member.branches.join(', ');
    if (job.isEmpty && branches.isEmpty) return const SizedBox.shrink();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          HrPersonnelLabels.categoryIcon(HrCategoryKey.of(row.member.category)),
          size: AppDimensions.detailMiniIconSize,
          color: tone.ink,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: job,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (branches.isNotEmpty)
                  TextSpan(text: job.isEmpty ? branches : ' · $branches'),
              ],
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _foot(AppLocalizations l10n, bool hovered) {
    final dossier = row.dossier;
    return Row(
      children: [
        Expanded(
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              if (dossier != null && dossier.isKnown)
                StaffDossierMeter(dossier: dossier),
              HrFileSyncPill(state: row.sync, sending: sending, short: true),
              if (row.sync == RecordSyncState.failed)
                HrFileResendButton(
                  name: row.member.fullName,
                  onPressed: onResend,
                ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        EteeloRowEyeButton(
          tooltip: l10n.hrJoin(l10n.hrRosterOpen, row.member.fullName),
          onPressed: onOpen,
          hovered: hovered,
          rowIsTarget: true,
        ),
      ],
    );
  }
}
