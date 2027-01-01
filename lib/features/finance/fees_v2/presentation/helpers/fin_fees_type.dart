import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Les textes de l'écran, relevés sur la maquette : corps 13, précisions 12,
/// titres de bloc 14 ; chiffres de même largeur pour les montants.
abstract final class FinFeesType {
  static const _figures = [FontFeature.tabularFigures()];

  static final title = AppTypography.titleSmall.copyWith(
    color: AppColors.financeInk,
    fontWeight: FontWeight.w600,
  );
  static final body = AppTypography.finance.copyWith(
    color: AppColors.financeInk,
    fontWeight: FontWeight.w500,
  );
  static final strong = AppTypography.finance.copyWith(
    color: AppColors.financeInk,
    fontWeight: FontWeight.w600,
  );
  static final amount = AppTypography.finance.copyWith(
    color: AppColors.financeInk,
    fontWeight: FontWeight.w700,
    fontFeatures: _figures,
  );
  static final note = AppTypography.bodySmall.copyWith(
    color: AppColors.textMuted,
  );
  static final pill = AppTypography.labelSmall.copyWith(
    fontWeight: FontWeight.w700,
  );
}
