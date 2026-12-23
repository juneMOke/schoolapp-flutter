import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/money_bag_text.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_student.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les dollars puis les francs, toujours dans cet ordre (R2).
const cashierCurrencies = [CurrencyCode.usd, CurrencyCode.cdf];

TextStyle _amount(Color color) => AppTypography.bodyMedium.copyWith(
  color: color,
  fontWeight: FontWeight.w700,
  fontFeatures: const [FontFeature.tabularFigures()],
);

final _zero = AppTypography.bodyMedium.copyWith(
  color: AppColors.textMuted,
  fontWeight: FontWeight.w600,
);

/// « Déjà payé » : vert, « — $ » pour une devise sans versement.
class CashierPaidCell extends StatelessWidget {
  final CashierStudent student;
  final CrossAxisAlignment alignment;

  const CashierPaidCell({
    super.key,
    required this.student,
    this.alignment = CrossAxisAlignment.end,
  });

  @override
  Widget build(BuildContext context) => MoneyBagText(
    bag: student.paid,
    currencies: cashierCurrencies,
    compact: true,
    crossAxisAlignment: alignment,
    style: _amount(AppColors.financePaidInk),
    zeroStyle: _zero,
  );
}

/// « Reste à payer » : rouge, ou « Rien à payer » quand tout est soldé.
class CashierRemainingCell extends StatelessWidget {
  final CashierStudent student;
  final CrossAxisAlignment alignment;

  const CashierRemainingCell({
    super.key,
    required this.student,
    this.alignment = CrossAxisAlignment.end,
  });

  @override
  Widget build(BuildContext context) {
    if (student.nothingToPay) {
      return Text(
        AppLocalizations.of(context)!.finBillNothingToPay,
        style: _amount(AppColors.financePaidInk),
      );
    }
    return MoneyBagText(
      bag: student.remaining,
      currencies: cashierCurrencies,
      compact: true,
      crossAxisAlignment: alignment,
      style: _amount(AppColors.financeDueInk),
      zeroStyle: _zero,
    );
  }
}

/// L'œil qui ouvre le compte (I2).
class CashierOpenButton extends StatelessWidget {
  final String name;
  final VoidCallback onOpen;
  final bool emphasized;

  const CashierOpenButton({
    super.key,
    required this.name,
    required this.onOpen,
    this.emphasized = false,
  });

  @override
  Widget build(BuildContext context) => IconButton.filledTonal(
    tooltip: AppLocalizations.of(context)!.finBillOpenAccount(name),
    onPressed: onOpen,
    style: IconButton.styleFrom(
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.brSm),
      backgroundColor: emphasized
          ? AppColors.bleuProfond
          : AppColors.rowHoverWash,
      foregroundColor: emphasized
          ? AppColors.textOnDark
          : AppColors.bleuProfond,
    ),
    icon: const Icon(Icons.visibility_outlined),
  );
}
