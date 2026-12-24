import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/components/results/results_segmented.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/money/amount_input.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/domain/rules/cart_checkout.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/helpers/pos_text.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La devise, le montant à encaisser, le montant reçu et la monnaie. Espèces
/// seulement : aucun moyen à choisir.
class PosPayment extends StatefulWidget {
  final CartCheckout checkout;
  final ValueChanged<bool> onFrancs;
  final ValueChanged<int?> onReceived;

  const PosPayment({
    super.key,
    required this.checkout,
    required this.onFrancs,
    required this.onReceived,
  });

  @override
  State<PosPayment> createState() => _PosPaymentState();
}

class _PosPaymentState extends State<PosPayment> {
  late final _received = TextEditingController(
    text: _textOf(widget.checkout.cart.receivedCents),
  );

  static String _textOf(int? cents) =>
      cents == null ? '' : AmountInput.fromCents(cents);

  @override
  void didUpdateWidget(PosPayment old) {
    super.didUpdateWidget(old);
    // Le panier a effacé le montant reçu (devise changée, vente finie).
    if (widget.checkout.cart.receivedCents == null &&
        old.checkout.cart.receivedCents != null) {
      _received.clear();
    }
  }

  @override
  void dispose() {
    _received.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final checkout = widget.checkout;
    final cart = checkout.cart;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ResultsSegmented<bool>(
            value: cart.paysInFrancs,
            options: [
              (false, l10n.boutiquePosDollars),
              (true, l10n.boutiquePosFrancs),
            ],
            onChanged: widget.onFrancs,
          ),
        ),
        if (cart.francsForced) _note(l10n.boutiquePosFrancsOnly),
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
        const SizedBox(height: AppSpacing.md),
        LayoutBuilder(
          builder: (context, box) {
            final field = _receivedField(l10n);
            final change = _change(l10n);
            // Texte agrandi ou carte étroite : l'un sous l'autre.
            final scale = MediaQuery.textScalerOf(context).scale(1);
            if (box.maxWidth / scale < AppDimensions.boutiquePosPairMin) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  field,
                  const SizedBox(height: AppSpacing.sm),
                  change,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: field),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: change),
              ],
            );
          },
        ),
      ],
    );
  }

  /// D'où vient le montant en francs : la grille, le taux, l'arrondi.
  Widget _conversion(AppLocalizations l10n) {
    final checkout = widget.checkout;
    final rate = checkout.rate;
    if (!checkout.cart.paysInFrancs || checkout.cart.isEmpty) {
      return const SizedBox.shrink();
    }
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

  Widget _receivedField(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _label(l10n.boutiquePosReceived),
      const SizedBox(height: AppSpacing.xs),
      Semantics(
        label: l10n.boutiquePosReceived,
        child: TextField(
          controller: _received,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.,\s]')),
          ],
          decoration: InputDecoration(
            // `suffixText` ne se montre qu'au focus : la devise reste lisible.
            suffixIcon: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: _label(MoneyFormat.symbolOf(widget.checkout.currency)),
              ),
            ),
          ),
          // Vide : rien n'est dit. Illisible : zéro, donc « il manque ».
          onChanged: (raw) => widget.onReceived(
            raw.trim().isEmpty ? null : AmountInput.toCentsOrZero(raw) ?? 0,
          ),
        ),
      ),
    ],
  );

  Widget _change(AppLocalizations l10n) {
    final balance = widget.checkout.balanceCents;
    final short = balance != null && balance < 0;
    return Container(
      constraints: const BoxConstraints(
        minHeight: AppDimensions.minTouchTarget,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: AppRadius.brMd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label(short ? l10n.boutiquePosShort : l10n.boutiquePosChange),
          Text(
            balance == null
                ? PosText.none
                : PosText.money(balance.abs(), widget.checkout.currency),
            style: AppTypography.titleMedium.copyWith(
              color: short ? AppColors.error : AppColors.financeInk,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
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
