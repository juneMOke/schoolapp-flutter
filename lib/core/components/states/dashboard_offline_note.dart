import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';

/// Hors ligne, un tableau de bord montre sa dernière réponse gardée : datée,
/// et dite comme telle. Le texte vient de l'écran, qui sait ce qui attend le
/// réseau (exports, listes, clôture).
class DashboardOfflineNote extends StatelessWidget {
  final String message;
  final IconData icon;

  const DashboardOfflineNote({
    super.key,
    required this.message,
    this.icon = Icons.cloud_off_outlined,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingM - AppDimensions.spacingXS,
        vertical: AppDimensions.spacingS,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(AppDimensions.rtbCellRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: AppDimensions.spacingM + AppDimensions.spacingXS,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: AppDimensions.spacingS),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
