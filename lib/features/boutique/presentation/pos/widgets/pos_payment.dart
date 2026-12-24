import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_segmented.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_cart.dart';
import 'package:school_app_flutter/features/boutique/domain/rules/cart_checkout.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/helpers/pos_text.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/widgets/pos_cash_row.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La monnaie, le montant à encaisser, ce qui est donné et ce qui se rend.
/// Espèces seulement : aucun moyen à choisir. Un client peut régler une partie
/// en dollars et le reste en francs.
class PosPayment extends StatelessWidget {
  final CartCheckout checkout;
  final ValueChanged<CartPayMode> onMode;
  final ValueChanged<int?> onDollars;
  final void Function(String currency, int? cents) onReceived;

  const PosPayment({
    super.key,
    required this.checkout,
    required this.onMode,
    required this.onDollars,
    required this.onReceived,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cart = checkout.cart;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Un panier tout en francs n'a pas de monnaie à choisir.
        if (cart.dollarsDueCents > 0 || !cart.hasFrancPrices)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ResultsSegmented<CartPayMode>(
              value: cart.payMode,
              options: [
                (CartPayMode.dollars, l10n.boutiquePosDollars),
                (CartPayMode.francs, l10n.boutiquePosFrancs),
                (CartPayMode.both, l10n.boutiquePosBoth),
              ],
              onChanged: onMode,
            ),
          ),
        if (cart.hasFrancPrices) _note(l10n.boutiquePosFrancsOnly),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: AppSpacing.md,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _label(l10n.boutiquePosDue),
                Text(
                  PosText.due(checkout),
                  style: AppTypography.headlineMedium.copyWith(
                    color: AppColors.financeInk,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            _conversion(l10n),
          ],
        ),
        if (checkout.splits) ...[
          const SizedBox(height: AppSpacing.md),
          _dollars(l10n),
        ],
        for (final currency in checkout.receivable) ...[
          const SizedBox(height: AppSpacing.md),
          _received(l10n, currency),
        ],
      ],
    );
  }

  Widget _dollars(AppLocalizations l10n) {
    final francs = checkout.due?.amountIn(CurrencyCode.cdf);
    return PosCashRow(
      key: const ValueKey('dollars'),
      label: l10n.boutiquePosGivenDollars,
      currency: CurrencyCode.usd,
      cents: checkout.cart.dollarsCents,
      onChanged: onDollars,
      resultLabel: l10n.boutiquePosRestFrancs,
      result: francs == null ? PosText.none : MoneyFormat.compact(francs),
    );
  }

  Widget _received(AppLocalizations l10n, String currency) {
    final balance = checkout.balanceIn(currency);
    final short = balance != null && balance < 0;
    return PosCashRow(
      key: ValueKey('received-$currency'),
      label: l10n.boutiquePosReceived,
      currency: currency,
      cents: checkout.cart.receivedCents[currency],
      onChanged: (cents) => onReceived(currency, cents),
      resultLabel: short ? l10n.boutiquePosShort : l10n.boutiquePosChange,
      result: balance == null
          ? PosText.none
          : PosText.money(balance.abs(), currency),
      alert: short,
    );
  }

  /// D'où vient le montant en francs : la grille, le taux, l'arrondi.
  Widget _conversion(AppLocalizations l10n) {
    final rate = checkout.rate;
    if (checkout.settlement == null) return _note(l10n.boutiquePosNoRate);
    if (rate == null) return const SizedBox.shrink();
    final dollars = checkout.cart.totals.amountIn(CurrencyCode.usd);
    final rounding = checkout.settlement!.tenders.fold(
      0,
      (sum, tender) => sum + tender.roundingInCents,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (dollars != null)
          _note(l10n.boutiquePosGridPrice(MoneyFormat.compact(dollars))),
        _note(
          l10n.boutiquePosDayRate(
            MoneyFormat.compact(
              ExchangeRates.convert(const Money(100, CurrencyCode.usd), rate),
            ),
          ),
        ),
        if (rounding != 0)
          _note(
            l10n.boutiquePosRounding(
              '${rounding > 0 ? '+' : '−'}'
              '${PosText.money(rounding.abs(), CurrencyCode.cdf)}',
            ),
          ),
      ],
    );
  }

  Widget _label(String text) => Text(
    text,
    style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
  );

  Widget _note(String text) => Text(
    text,
    style: AppTextStyles.caption.copyWith(color: AppColors.textMutedAa),
  );
}
