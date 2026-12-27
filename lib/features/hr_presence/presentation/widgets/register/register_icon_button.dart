import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';

/// Un geste secondaire d'une ligne : carré gris de 32, zone d'appui de 48.
class RegisterIconButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const RegisterIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: AppDimensions.minTouchTarget,
    child: IconButton(
      tooltip: label,
      onPressed: onPressed,
      padding: EdgeInsets.zero,
      icon: Container(
        width: AppDimensions.hrPresRegAvatarSmall,
        height: AppDimensions.hrPresRegAvatarSmall,
        decoration: const BoxDecoration(
          color: AppColors.finFeesDateSoft,
          borderRadius: AppRadius.brSm,
        ),
        child: Icon(icon, size: AppSpacing.lg, color: AppColors.financeInk),
      ),
    ),
  );
}
