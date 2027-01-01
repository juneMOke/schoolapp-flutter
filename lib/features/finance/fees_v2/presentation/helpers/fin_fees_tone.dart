import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_schedule_data.dart';

/// Les teintes de l'écran : celle d'un frais (son rang dans l'année, stable
/// d'une classe à l'autre) et celle d'une devise.
abstract final class FinFeesTone {
  static Color ofFee(FeeScheduleData data, String feeItemId) {
    final i = data.items.indexWhere((f) => f.id == feeItemId);
    const tones = AppColors.finFeesFeeTones;
    return tones[(i < 0 ? 0 : i) % tones.length];
  }

  /// Pastille de devise : (fond, encre) — francs en vert, dollars en bleu.
  static (Color, Color) ofCurrency(String currency) =>
      CurrencyCode.normalize(currency) == CurrencyCode.cdf
      ? (AppColors.finFeesCdfSoft, AppColors.vertSavane)
      : (AppColors.finFeesUsdSoft, AppColors.bleuArdoise);
}
