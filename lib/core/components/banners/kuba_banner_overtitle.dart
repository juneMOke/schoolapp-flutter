import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';

/// Le sur-titre or, en capitales espacées ; en casse d'origine et sans
/// espacement avec [caps] à faux (compte de l'Encaissement v2 : « Compte
/// élève · 1ère primaire »).
class KubaBannerOvertitle extends StatelessWidget {
  final String text;
  final bool caps;

  const KubaBannerOvertitle(this.text, {super.key, this.caps = true});

  @override
  Widget build(BuildContext context) => Text(
    caps ? text.toUpperCase() : text,
    style: AppTextStyles.badge.copyWith(
      color: AppColors.orDoux,
      letterSpacing: caps
          ? AppDimensions.enrollmentBannerOvertitleSpacing
          : null,
    ),
  );
}
