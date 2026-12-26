import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/avatars/person_sync_avatar.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_staff_member_row.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/common/hr_sync_legend.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Qui est l'agent, dans une ligne : son avatar et l'état de sa fiche, son nom
/// (le prénom en retrait), sa fonction et ses matières.
class HrAgentLines extends StatelessWidget {
  final HrStaffMemberRow row;

  /// `null` tant que le fichier de la tablette n'est pas lu : aucune pastille
  /// ne prétend savoir.
  final RecordSyncState? sync;

  const HrAgentLines({super.key, required this.row, required this.sync});

  @override
  Widget build(BuildContext context) {
    final name = AppTypography.labelLarge.copyWith(
      color: AppColors.financeInk,
      fontWeight: FontWeight.w600,
    );
    final first = row.firstName?.trim() ?? '';
    final family = [
      row.lastName,
      row.middleName ?? '',
    ].map((part) => part.trim()).where((part) => part.isNotEmpty).join(' ');
    final role = [
      if (row.jobTitle?.trim() case final job? when job.isNotEmpty) job,
      if (row.branches.isNotEmpty) row.branches.join(', '),
    ].join(' · ');
    return Row(
      children: [
        _avatar(context),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text.rich(
                TextSpan(
                  text: family,
                  children: [
                    if (first.isNotEmpty)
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
              if (role.isNotEmpty)
                Text(
                  role,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _avatar(BuildContext context) {
    final state = sync;
    if (state == null) {
      return PersonAvatar(
        firstName: row.firstName ?? '',
        lastName: row.lastName,
        personId: row.id,
        size: AppDimensions.finDashRowAvatar,
      );
    }
    // La pastille ne se lit qu'à la couleur : l'assistance vocale l'entend.
    return Semantics(
      label: HrSyncLegend.labelOf(AppLocalizations.of(context)!, state),
      child: PersonSyncAvatar(
        firstName: row.firstName ?? '',
        lastName: row.lastName,
        personId: row.id,
        sync: state,
        size: AppDimensions.finDashRowAvatar,
      ),
    );
  }
}
