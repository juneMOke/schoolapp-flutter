import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Un avis de la page, sur fond ocre pâle : le début en gras, la suite, et un
/// lien souligné au bout (« Les passer en revue »).
class CalendarNoticeLine extends StatelessWidget {
  final IconData icon;
  final String lead;
  final String text;
  final String? link;
  final VoidCallback? onLink;

  const CalendarNoticeLine({
    super.key,
    required this.icon,
    required this.lead,
    required this.text,
    this.link,
    this.onLink,
  });

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.bodySmall.copyWith(
      color: AppColors.calendarVerifyInk,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      constraints: const BoxConstraints(
        minHeight: AppDimensions.minTouchTarget,
      ),
      decoration: BoxDecoration(
        color: AppColors.calendarVerifySoft,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.calendarVerifyBorder),
      ),
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          Icon(
            icon,
            size: AppDimensions.agendaActionIcon,
            color: AppColors.calendarVerifyInk,
          ),
          Expanded(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: lead,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        TextSpan(text: ' $text'),
                      ],
                    ),
                    style: style,
                  ),
                ),
                if (link case final link?)
                  TextButton(
                    onPressed: onLink,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.bleuArdoise,
                      minimumSize: const Size(0, AppDimensions.minTouchTarget),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                      ),
                      textStyle: AppTypography.bodySmall.copyWith(
                        fontWeight: FontWeight.w700,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                    child: Text(link),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
