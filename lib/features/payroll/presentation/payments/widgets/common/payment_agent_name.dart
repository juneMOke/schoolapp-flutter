import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';

/// Un agent sur une ligne : son avatar, « NOM POST-NOM Prénom », et ce que
/// l'écran dit de lui dessous.
class PaymentAgentName extends StatelessWidget {
  final StaffMember? member;
  final String staffMemberId;
  final Widget? below;

  /// Une ligne éteinte (agent soldé dans un assistant).
  final bool muted;

  const PaymentAgentName({
    super.key,
    required this.member,
    required this.staffMemberId,
    this.below,
    this.muted = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.labelLarge.copyWith(
      color: AppColors.financeInk,
      fontWeight: FontWeight.w600,
    );
    final member = this.member;
    final row = Row(
      children: [
        PersonAvatar(
          firstName: member?.firstName ?? '',
          lastName: member?.lastName ?? staffMemberId,
          personId: staffMemberId,
          size: AppDimensions.payAgentAvatar,
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text.rich(
                TextSpan(
                  text: familyOf(member, staffMemberId),
                  children: [
                    if (member != null && member.firstName.trim().isNotEmpty)
                      TextSpan(
                        text: ' ${member.firstName.trim()}',
                        style: style.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                  ],
                ),
                style: style,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              ?below,
            ],
          ),
        ),
      ],
    );
    return muted
        ? Opacity(opacity: AppDimensions.kubaBannerActionDisabled, child: row)
        : row;
  }

  static String familyOf(StaffMember? member, String fallback) => member == null
      ? fallback
      : [member.lastName, member.middleName ?? '']
            .map((part) => part.trim())
            .where((part) => part.isNotEmpty)
            .join(' ')
            .toUpperCase();

  static String fullOf(StaffMember? member, String fallback) => [
    familyOf(member, fallback),
    member?.firstName.trim() ?? '',
  ].where((part) => part.isNotEmpty).join(' ');
}
