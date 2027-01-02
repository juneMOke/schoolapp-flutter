import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/amount_input.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/helpers/collect_look.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_field_label.dart';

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

  /// Le montant vaut déjà tout le reste : « Tout » paraît choisi.
  final bool allSelected;
  final ValueChanged<int?> onChanged;
  final bool readOnly;

  /// L'encre du montant et le fond du champ (maquette).
  final Color ink;
  final Color fill;

  const CollectAmountField({
    super.key,
    required this.label,
    required this.currency,
    required this.cents,
    required this.onChanged,
    this.allLabel,
    this.onAll,
    this.allSelected = false,
    this.readOnly = false,
    this.ink = AppColors.financeInk,
    this.fill = AppColors.surfaceRaised,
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
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      CollectFieldLabel(
        widget.label,
        action: widget.allLabel,
        onAction: widget.onAll,
        selected: widget.allSelected,
      ),
      _box(context),
    ],
  );

  /// Le cadre, à la hauteur de la bascule voisine ; toute sa surface donne
  /// le focus.
  Widget _box(BuildContext context) => MouseRegion(
    cursor: SystemMouseCursors.text,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _focus.requestFocus,
      child: ListenableBuilder(
        listenable: _focus,
        builder: (context, child) => AnimatedContainer(
          duration: etDuration(context, AppMotion.fast),
          constraints: BoxConstraints(
            minHeight: CollectLook.target(
              context,
              AppDimensions.finCollectControl,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          decoration: BoxDecoration(
            color: widget.readOnly ? AppColors.surfaceAlt : widget.fill,
            borderRadius: AppRadius.brMd,
            border: Border.all(
              color: _focus.hasFocus
                  ? AppColors.orDoux
                  : AppColors.finCollectFieldBorder,
            ),
          ),
          child: child,
        ),
        child: Row(
          children: [
            Expanded(child: _input()),
            const SizedBox(width: AppSpacing.sm),
            ExcludeSemantics(
              child: Text(
                MoneyFormat.symbolOf(widget.currency),
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _input() => Semantics(
    label: '${widget.label} (${MoneyFormat.symbolOf(widget.currency)})',
    child: TextField(
      controller: _controller,
      focusNode: _focus,
      readOnly: widget.readOnly,
      textAlign: TextAlign.end,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: AppTypography.titleMedium.copyWith(
        color: widget.ink,
        fontWeight: FontWeight.w700,
      ),
      decoration: const InputDecoration(
        isCollapsed: true,
        filled: false,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
      ),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,\s]')),
      ],
      // Illisible vaut zéro, donc « montant à corriger » : jamais `null`,
      // qui voudrait dire « tout le reste » (le bouton « Tout »).
      onChanged: (raw) => widget.onChanged(AmountInput.toCentsOrZero(raw) ?? 0),
    ),
  );
}
