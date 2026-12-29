import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Un avis ambre de la liste : icône, titre gras suivi de sa phrase, et un
/// geste facultatif dessous. [EteeloNotice] ne porte ni titre ni liste.
class CalendarsNoticeBox extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final Widget? action;

  const CalendarsNoticeBox({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.action,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    child: Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.feeStatusPartialSoft,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.agdCalOfflineBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          Icon(
            icon,
            size: AppDimensions.agdCalMedallionIcon,
            color: AppColors.staffPartialInk,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.sm,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: title, style: AppTypography.agdCalStrong),
                      TextSpan(text: body.contains('\n') ? '\n' : ' '),
                      TextSpan(text: body),
                    ],
                  ),
                  style: AppTypography.resultsBannerText.copyWith(
                    color: AppColors.staffPartialInk,
                  ),
                ),
                ?action,
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
