import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_amount_formatter.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/amount_input.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_currency.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_tones.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un montant de caisse : saisie libre (espaces et séparateurs tolérés), 0
/// accepté, en grand, sa devise à droite dans le cadre.
class TreasuryAmountField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final TreasuryCurrency currency;
  final bool enabled;
  final bool showError;
  final ValueChanged<String>? onChanged;

  /// À droite du libellé (la bascule « Montant | Par billetage »).
  final Widget? trailing;

  const TreasuryAmountField({
    super.key,
    required this.controller,
    required this.label,
    required this.currency,
    this.enabled = true,
    this.showError = false,
    this.onChanged,
    this.trailing,
  });

  /// Les centimes lus, ou `null` si le champ ne dit pas un montant valable
  /// dans cette devise (illisible, ou centimes de franc).
  static int? read(String text, TreasuryCurrency currency) {
    final cents = AmountInput.toCentsOrZero(text);
    if (cents == null || !currency.acceptsCents(cents)) return null;
    return cents;
  }

  /// Le montant rangé, réécrit pour pré-remplir le champ (« 4 820 »).
  static String formatForInput(int amountInCents) =>
      TreasuryAmountFormatter.group(AmountInput.fromCents(amountInCents));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cents = AmountInput.toCentsOrZero(controller.text);
    final error = !showError
        ? null
        : cents == null
        ? l10n.treasuryAmountInvalid
        : !currency.acceptsCents(cents)
        ? l10n.treasuryAmountWholeFrancs
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        TreasuryAmountLabel(label: label, trailing: trailing),
        const SizedBox(height: AppSpacing.sm),
        Semantics(label: label, child: _input(error)),
      ],
    );
  }

  Widget _input(String? error) => TextField(
    controller: controller,
    enabled: enabled,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    textInputAction: TextInputAction.next,
    inputFormatters: const [TreasuryAmountFormatter()],
    onChanged: onChanged,
    style: AppTextStyles.moneyTabular.copyWith(
      fontSize: AppDimensions.treasuryAmountFieldSize,
      fontWeight: FontWeight.w700,
      color: AppColors.bleuProfond,
    ),
    decoration: InputDecoration(
      filled: true,
      fillColor: AppColors.surfaceRaised,
      errorText: error,
      errorMaxLines: 2,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      suffixIconConstraints: const BoxConstraints(),
      suffixIcon: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: _CurrencyBadge(currency),
      ),
      enabledBorder: _border(AppColors.border),
      disabledBorder: _border(AppColors.border),
      focusedBorder: _border(AppColors.orDoux, width: 2),
      errorBorder: _border(AppColors.error),
      focusedErrorBorder: _border(AppColors.error, width: 2),
    ),
  );

  static OutlineInputBorder _border(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: AppRadius.brMd,
        borderSide: BorderSide(color: color, width: width),
      );
}

/// Le libellé d'un montant, et ce qui se règle à sa droite.
class TreasuryAmountLabel extends StatelessWidget {
  final String label;
  final Widget? trailing;

  const TreasuryAmountLabel({super.key, required this.label, this.trailing});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: ExcludeSemantics(
          child: Text(label, style: AppTypography.labelFormLarge),
        ),
      ),
      if (trailing case final trailing?) ...[
        const SizedBox(width: AppSpacing.sm),
        trailing,
      ],
    ],
  );
}

class _CurrencyBadge extends StatelessWidget {
  final TreasuryCurrency currency;

  const _CurrencyBadge(this.currency);

  @override
  Widget build(BuildContext context) {
    final tone = TreasuryTones.currency(currency);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tone.soft,
        borderRadius: AppRadius.brSm,
        border: Border.all(color: tone.border),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs / 2,
        ),
        child: Text(
          currency.code,
          style: AppTypography.labelSmall.copyWith(
            color: tone.ink,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
