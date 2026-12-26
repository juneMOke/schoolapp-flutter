import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/common/hr_sync_legend.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/file/hr_file_identity.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_file_row.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/common/staff_avatar.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Qui est l'agent, dans une ligne de la liste : avatar et pastille, nom (le
/// prénom en retrait), matricule.
class HrFileRowIdentity extends StatelessWidget {
  final StaffFileRow row;

  const HrFileRowIdentity({super.key, required this.row});

  @override
  Widget build(BuildContext context) {
    final member = row.member;
    final name = AppTypography.calendarRowTitle.copyWith(
      color: AppColors.textPrimary,
    );
    return Row(
      children: [
        // La pastille ne se lit qu'à la couleur : l'assistance vocale l'entend.
        Semantics(
          label: HrSyncLegend.labelOf(AppLocalizations.of(context)!, row.sync),
          child: StaffAvatar(
            member: member,
            sync: row.sync,
            size: AppDimensions.hrFileRowAvatar,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text.rich(
                TextSpan(
                  text: hrFileFamilyName(member),
                  children: [
                    if (member.firstName.trim() case final first
                        when first.isNotEmpty)
                      TextSpan(
                        text: ' $first',
                        style: name.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                  ],
                ),
                style: name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.xs / 2),
              HrFileNumber(member: member),
            ],
          ),
        ),
      ],
    );
  }
}

/// La fonction de l'agent, ses branches dessous.
class HrFileRowJob extends StatelessWidget {
  final StaffFileRow row;

  const HrFileRowJob({super.key, required this.row});

  @override
  Widget build(BuildContext context) {
    final job = row.member.jobTitle?.trim() ?? '';
    final branches = row.member.branches.join(', ');
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (job.isNotEmpty)
            Text(
              job,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          if (branches.isNotEmpty)
            Text(
              branches,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
        ],
      ),
    );
  }
}
