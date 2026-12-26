import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/money/amount_input.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Un montant saisi au comptoir et, à côté, ce qui en découle (monnaie à
/// rendre, reste en francs).
class PosCashRow extends StatefulWidget {
  final String label;
  final String currency;
  final int? cents;
  final ValueChanged<int?> onChanged;
  final String resultLabel;
  final String result;

  /// Ce qui découle est un manque.
  final bool alert;

  const PosCashRow({
    super.key,
    required this.label,
    required this.currency,
    required this.cents,
    required this.onChanged,
    required this.resultLabel,
    required this.result,
    this.alert = false,
  });

  @override
  State<PosCashRow> createState() => _PosCashRowState();
}

class _PosCashRowState extends State<PosCashRow> {
  late final _amount = TextEditingController(
    text: switch (widget.cents) {
      final cents? => AmountInput.fromCents(cents),
      null => '',
    },
  );

  @override
  void didUpdateWidget(PosCashRow old) {
    super.didUpdateWidget(old);
    // Le panier a effacé le montant (monnaie changée, vente finie).
    if (widget.cents == null && old.cents != null) _amount.clear();
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      // Texte agrandi ou carte étroite : l'un sous l'autre.
      final scale = MediaQuery.textScalerOf(context).scale(1);
      if (box.maxWidth / scale < AppDimensions.boutiquePosPairMin) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _field(),
            const SizedBox(height: AppSpacing.sm),
            _result(),
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(child: _field()),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: _result()),
        ],
      );
    },
  );

  Widget _field() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _caption(widget.label),
      const SizedBox(height: AppSpacing.xs),
      Semantics(
        label: '${widget.label}, ${MoneyFormat.symbolOf(widget.currency)}',
        child: TextField(
          controller: _amount,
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
                child: _caption(MoneyFormat.symbolOf(widget.currency)),
              ),
            ),
          ),
          // Vide : rien n'est dit. Illisible : zéro, donc « il manque ».
          onChanged: (raw) => widget.onChanged(
            raw.trim().isEmpty ? null : AmountInput.toCentsOrZero(raw) ?? 0,
          ),
        ),
      ),
    ],
  );

  Widget _result() => Container(
    constraints: const BoxConstraints(minHeight: AppDimensions.minTouchTarget),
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
        _caption(widget.resultLabel),
        Text(
          widget.result,
          style: AppTypography.titleMedium.copyWith(
            color: widget.alert ? AppColors.error : AppColors.financeInk,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );

  static Widget _caption(String text) => Text(
    text,
    style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
  );
}
