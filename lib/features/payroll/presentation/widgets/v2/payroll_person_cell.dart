import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/file/hr_file_identity.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/common/staff_avatar.dart';

/// Un agent dans une ligne : sa photo, son nom (le prénom en retrait, sur deux
/// lignes au besoin : jamais coupé), et ce que l'écran dit dessous.
class PayrollPersonCell extends StatelessWidget {
  /// `null` : la fiche n'est pas sur la tablette ; [fallback] se lit alors.
  final StaffMember? member;
  final String fallback;
  final Widget? below;

  const PayrollPersonCell({
    super.key,
    required this.member,
    required this.fallback,
    this.below,
  });

  static TextSpan nameSpan(
    StaffMember? member,
    String fallback, {
    TextStyle? style,
    Color given = AppColors.textSecondary,
  }) {
    if (member == null) return TextSpan(text: fallback, style: style);
    final first = member.firstName.trim();
    return TextSpan(
      text: hrFileFamilyName(member),
      style: style,
      children: [
        if (first.isNotEmpty)
          TextSpan(
            text: ' $first',
            style: TextStyle(color: given, fontWeight: FontWeight.w400),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final member = this.member;
    return Row(
      children: [
        if (member != null) ...[
          StaffAvatar(
            member: member,
            sync: member.syncState,
            size: AppDimensions.hrFileRowAvatar,
          ),
          const SizedBox(width: AppSpacing.md),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text.rich(
                nameSpan(
                  member,
                  fallback,
                  style: AppTypography.calendarRowTitle.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              if (below case final below?) ...[
                const SizedBox(height: AppSpacing.xs),
                below,
              ],
            ],
          ),
        ),
      ],
    );
  }
}
