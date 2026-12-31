import 'package:school_app_flutter/core/money/currency_code.dart';

/// La part à verser et son arrondi (contrat Paie v2, §3.2). Entiers seulement,
/// toujours vers le bas : l'arrondi ne fait jamais payer plus que le dû.
abstract final class PayrollPaymentShare {
  static const int minPercent = 1;
  static const int maxPercent = 100;

  /// Les pas proposés, en centimes, par devise.
  static const Map<String, List<int>> roundingSteps = {
    CurrencyCode.usd: [1, 100, 500, 1000],
    CurrencyCode.cdf: [1, 5000, 10000, 50000],
  };

  static List<int> stepsOf(String currency) =>
      roundingSteps[CurrencyCode.normalize(currency)] ?? const [1];

  /// Un montant fixe d'agent ([fixedPayoutInCents]) remplace la part : il
  /// reste à en verser le fixe moins [committedInCents], déjà versé ou réservé.
  static int amountOf({
    required int availableInCents,
    required int sharePercent,
    required int roundingStepInCents,
    int? fixedPayoutInCents,
    int committedInCents = 0,
  }) {
    if (availableInCents <= 0) return 0;
    final int raw;
    if (fixedPayoutInCents == null) {
      raw = availableInCents * sharePercent ~/ 100;
    } else {
      final left = fixedPayoutInCents - committedInCents;
      raw = left < availableInCents ? left : availableInCents;
    }
    if (raw <= 0) return 0;
    final step = roundingStepInCents < 1 ? 1 : roundingStepInCents;
    return raw - raw % step;
  }

  /// Un montant saisi à la main : de 1 centime au disponible, sans arrondi.
  static bool isAdjustedValid(int amountInCents, int availableInCents) =>
      amountInCents >= 1 && amountInCents <= availableInCents;
}
