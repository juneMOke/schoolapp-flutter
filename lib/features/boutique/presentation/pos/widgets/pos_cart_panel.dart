import 'package:school_app_flutter/features/boutique/presentation/pos/widgets/pos_clear_popin.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/components/motion/et_feedback.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/money/cash_register_lock.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/cart_blocker.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/cart_line.dart';
import 'package:school_app_flutter/features/boutique/domain/rules/cart_checkout.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/bloc/pos_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/helpers/pos_text.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/widgets/pos_cart_button.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/widgets/pos_cart_line.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/widgets/pos_panel.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/widgets/pos_payer.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/widgets/pos_payment.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc C : les lignes, le paiement, « Encaisser ». Le même contenu à côté du
/// catalogue et dans la feuille du téléphone.
class PosCartPanel extends StatelessWidget {
  final PosState state;
  final PosCubit cubit;
  final Map<String, String> levelLabels;
  final Future<CartBeneficiary?> Function(BuildContext context) pickStudent;
  final VoidCallback onCollect;

  /// Arrivées d'articles au panier (M7).
  final int arrivals;

  const PosCartPanel({
    super.key,
    required this.state,
    required this.cubit,
    required this.levelLabels,
    required this.pickStudent,
    required this.onCollect,
    this.arrivals = 0,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final checkout = state.checkout;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PosPanel(child: _cart(context, l10n, checkout)),
        const SizedBox(height: AppSpacing.md),
        PosPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PosPayment(
                checkout: checkout,
                onMode: cubit.setPayMode,
                onDollars: cubit.setDollars,
                onFrancsInDollars: cubit.payFrancsInDollars,
                onReceived: cubit.setReceived,
              ),
              const Divider(height: AppSpacing.xl, color: AppColors.border),
              PosPayer(
                payer: state.cart.payer,
                match: state.payerMatch,
                onChanged: cubit.setPayer,
              ),
              const SizedBox(height: AppSpacing.md),
              _collect(l10n, checkout),
            ],
          ),
        ),
      ],
    );
  }

  Widget _cart(
    BuildContext context,
    AppLocalizations l10n,
    CartCheckout checkout,
  ) {
    final cart = state.cart;
    final delivery = state.delivery;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            EtPulse(
              trigger: arrivals,
              child: PosCartIcon(
                count: cart.articleCount,
                color: AppColors.bleuArdoise,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: l10n.boutiquePosCart,
                  style: AppTypography.titleMedium.copyWith(
                    color: AppColors.financeInk,
                    fontWeight: FontWeight.w700,
                  ),
                  children: [
                    if (!cart.isEmpty)
                      TextSpan(
                        text:
                            ' · ${l10n.boutiquePosArticles(cart.articleCount)}'
                            ' · ${PosText.due(checkout)}',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (!cart.isEmpty)
              TextButton(
                onPressed: () async {
                  if (await confirmClearCart(context, cart.articleCount)) {
                    cubit.clearCart();
                  }
                },
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.textSecondary,
                ),
                child: Text(l10n.boutiquePosClear),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (cart.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Text(
              l10n.boutiquePosCartHint,
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textMutedAa,
              ),
            ),
          ),
        for (final line in cart.lines)
          Padding(
            key: ValueKey(line.key),
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: PosCartLine(
              line: line,
              later: delivery.laterOf(line.key),
              levelLabels: levelLabels,
              flash: state.freshLines.contains(line.key)
                  ? state.additions
                  : null,
              onPickStudent: () async {
                final student = await pickStudent(context);
                if (student != null) cubit.assignStudent(line.key, student);
              },
              onClearStudent: () => cubit.clearStudent(line.key),
              onLevel: (level) => cubit.setLevel(line.key, level),
              onQuantity: (value) => cubit.setQuantity(line.key, value),
              onLeave: () => cubit.startRemoving(line.key),
              onRemove: () => cubit.removeLine(line.key),
            ),
          ),
        if (delivery.laterCount > 0)
          PosLaterNotice(
            strong: l10n.boutiquePosLater(delivery.laterCount),
            text: l10n.boutiquePosLaterNote,
          ),
      ],
    );
  }

  Widget _collect(AppLocalizations l10n, CartCheckout checkout) {
    final due = checkout.due;
    final failure = state.saleFailure;
    final emptyCart = checkout.blockers.any(
      (blocker) => blocker.kind == CartBlockerKind.emptyCart,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PermissionGate.access(
          kBoutiqueCollectAccess,
          fallback: _note(l10n.boutiquePosNoRight, EtTone.neutral),
          child: KubaButton(
            icon: Icons.check,
            busy: state.collecting,
            height: AppDimensions.boutiqueSaleActionHeight,
            label: due == null || emptyCart
                ? l10n.boutiquePosCollectPlain
                : l10n.boutiquePosCollect(PosText.due(checkout)),
            onPressed: checkout.canCollect && state.leaving.isEmpty
                ? onCollect
                : null,
          ),
        ),
        if (failure != null)
          _note(switch (failure) {
            SaleAmountChangedFailure() => l10n.boutiquePosAmountChanged,
            CashRegisterClosedFailure(:final currency) =>
              l10n.cashRegisterClosedHeld(currency),
            _ => l10n.boutiqueSaleFailed,
          }, EtTone.danger)
        else if (!emptyCart && checkout.blockers.isNotEmpty)
          _note(PosText.missing(checkout, l10n), EtTone.warn),
      ],
    );
  }

  Widget _note(String text, EtTone tone) => Semantics(
    liveRegion: true,
    child: Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: AppTypography.bodySmall.copyWith(color: tone.strong),
      ),
    ),
  );
}
