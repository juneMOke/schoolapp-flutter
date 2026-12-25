import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_segmented.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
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
  final ValueChanged<bool> onFrancsInDollars;
  final void Function(String currency, int? cents) onReceived;

  const PosPayment({
    super.key,
    required this.checkout,
    required this.onMode,
    required this.onDollars,
    required this.onFrancsInDollars,
    required this.onReceived,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cart = checkout.cart;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Un choix par monnaie de prix, comme au guichet des frais.
        if (cart.dollarsDueCents > 0 || cart.francsDueCents == 0) ...[
          if (cart.francsDueCents > 0) _label(l10n.boutiquePosDollarPrices),
          _choice<CartPayMode>(cart.payMode, [
            (CartPayMode.dollars, l10n.boutiquePosDollars),
            (CartPayMode.francs, l10n.boutiquePosFrancs),
            (CartPayMode.both, l10n.boutiquePosBoth),
          ], onMode),
        ],
        if (cart.francsDueCents > 0) ...[
          if (cart.dollarsDueCents > 0) const SizedBox(height: AppSpacing.sm),
          _label(l10n.boutiquePosFrancPrices),
          _choice<bool>(cart.francsInDollars, [
            (false, l10n.boutiquePosFrancs),
            (true, l10n.boutiquePosDollars),
          ], onFrancsInDollars),
        ],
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

  Widget _choice<T>(
    T value,
    List<(T, String)> options,
    ValueChanged<T> onChanged,
  ) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: ResultsSegmented<T>(
      value: value,
      options: options,
      onChanged: onChanged,
    ),
  );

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
    // La monnaie en francs d'un prix payé en dollars se rend même sans montant
    // reçu saisi ; elle s'affiche une fois, sur la première ligne.
    final change = MoneyBag.of([
      if (balance != null) Money(balance, currency),
      if (currency == checkout.receivable.first &&
          checkout.francChangeCents > 0)
        Money(checkout.francChangeCents, CurrencyCode.cdf),
    ]);
    return PosCashRow(
      key: ValueKey('received-$currency'),
      label: l10n.boutiquePosReceived,
      currency: currency,
      cents: checkout.cart.receivedCents[currency],
      onChanged: (cents) => onReceived(currency, cents),
      resultLabel: short ? l10n.boutiquePosShort : l10n.boutiquePosChange,
      result: short
          ? PosText.money(-balance, currency)
          : change.isEmpty
          ? PosText.none
          : PosText.bag(change.isAllZero ? change : change.withoutZeros),
      alert: short,
    );
  }

  /// D'où vient le montant en francs : la grille, le taux, l'arrondi.
  Widget _conversion(AppLocalizations l10n) {
    final rate = checkout.rate;
    if (checkout.settlement == null) return _note(l10n.boutiquePosNoRate);
    if (rate == null) return const SizedBox.shrink();
    // Les prix convertis : leur monnaie n'est pas celle qui est reçue.
    final converted = MoneyBag.of([
      for (final price in checkout.cart.totals.entries)
        if (checkout.settlement!.tenders.any(
          (t) =>
              t.pivotCurrency == price.currency && t.currency != price.currency,
        ))
          price,
    ]);
    final rounding = checkout.settlement!.tenders.fold(
      0,
      (sum, tender) => sum + tender.roundingInCents,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (converted.isNotEmpty)
          _note(l10n.boutiquePosGridPrice(PosText.bag(converted))),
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
