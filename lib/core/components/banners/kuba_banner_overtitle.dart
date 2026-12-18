import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';

/// Le sur-titre or, en capitales espacées.
class KubaBannerOvertitle extends StatelessWidget {
  final String text;

  const KubaBannerOvertitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: AppTextStyles.badge.copyWith(
      color: AppColors.orDoux,
      letterSpacing: AppDimensions.enrollmentBannerOvertitleSpacing,
    ),
  );
}
