import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/amount_input.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Un montant de la carte d'un frais : libellé, « Tout : … » à droite, champ
/// aligné à droite suffixé de sa devise. Le champ suit la valeur calculée
/// tant qu'il n'a pas le focus ; une frappe la remplace.
class CollectAmountField extends StatefulWidget {
  final String label;
  final String currency;

  /// Le montant affiché quand l'agent ne tape pas (calculé ou « Tout »).
  final int? cents;

  /// « Tout : 80 $ » ou « Tout » : remet le reste.
  final String? allLabel;
  final VoidCallback? onAll;
  final ValueChanged<int?> onChanged;
  final bool readOnly;

  const CollectAmountField({
    super.key,
    required this.label,
    required this.currency,
    required this.cents,
    required this.onChanged,
    this.allLabel,
    this.onAll,
    this.readOnly = false,
  });

  @override
  State<CollectAmountField> createState() => _CollectAmountFieldState();
}

class _CollectAmountFieldState extends State<CollectAmountField> {
  final _focus = FocusNode();
  late final _controller = TextEditingController(text: _textOf(widget.cents));

  /// « 80 », « 228 000 », « 33,50 » : groupé, sans centimes inutiles.
  String _textOf(int? cents) {
    if (cents == null) return '';
    final m = Money(cents, widget.currency);
    return MoneyFormat.compact(
      m,
    ).replaceAll(MoneyFormat.symbolOf(widget.currency), '').trim();
  }

  @override
  void didUpdateWidget(CollectAmountField old) {
    super.didUpdateWidget(old);
    if (_focus.hasFocus) return;
    final text = _textOf(widget.cents);
    if (_controller.text != text) _controller.text = text;
  }

  @override
  void dispose() {
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final label = AppTypography.labelMedium.copyWith(
      color: AppColors.textSecondary,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          // Même hauteur avec ou sans « Tout » : deux champs côte à côte
          // restent alignés.
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
          ),
          child: Row(
            children: [
              Expanded(child: Text(widget.label, style: label)),
              if (widget.allLabel case final all?)
                TextButton(
                  onPressed: widget.onAll,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.bleuArdoise,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                    ),
                    textStyle: AppTypography.labelMedium.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: Text(all),
                ),
            ],
          ),
        ),
        TextField(
          controller: _controller,
          focusNode: _focus,
          readOnly: widget.readOnly,
          textAlign: TextAlign.end,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: AppTypography.titleMedium.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: widget.readOnly
                ? AppColors.surfaceAlt
                : AppColors.surface,
            suffixText: MoneyFormat.symbolOf(widget.currency),
            suffixStyle: AppTypography.bodyMedium.copyWith(
              color: AppColors.textMuted,
            ),
            border: const OutlineInputBorder(borderRadius: AppRadius.brMd),
            enabledBorder: const OutlineInputBorder(
              borderRadius: AppRadius.brMd,
              borderSide: BorderSide(color: AppColors.border),
            ),
          ),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.,\s]')),
          ],
          // Illisible vaut zéro, donc « montant à corriger » : jamais `null`,
          // qui voudrait dire « tout le reste » (le bouton « Tout »).
          onChanged: (raw) =>
              widget.onChanged(AmountInput.toCentsOrZero(raw) ?? 0),
        ),
      ],
    );
  }
}
