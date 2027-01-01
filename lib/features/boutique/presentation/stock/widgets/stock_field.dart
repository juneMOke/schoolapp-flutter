import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Une case chiffrée : quantité reçue, compté, prix de la grille. Prendre le
/// focus sélectionne tout, comme un tableur : taper remplace.
class StockField extends StatefulWidget {
  final String value;
  final ValueChanged<String> onChanged;

  /// Ce que la case demande (« Polo Lacoste, 6 ans »), lu à voix haute.
  final String semanticLabel;
  final String? hint;

  /// « $ », à droite du nombre.
  final String? suffix;
  final TextAlign align;
  final List<TextInputFormatter> formatters;
  final bool decimal;
  final bool invalid;
  final bool changed;
  final bool enabled;
  final bool autofocus;
  final FocusNode? focusNode;
  final VoidCallback? onEnter;

  const StockField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    this.hint,
    this.suffix,
    this.align = TextAlign.center,
    this.formatters = const [],
    this.decimal = false,
    this.invalid = false,
    this.changed = false,
    this.enabled = true,
    this.autofocus = false,
    this.focusNode,
    this.onEnter,
  });

  /// Quatre chiffres au plus : une quantité d'étagère.
  static final List<TextInputFormatter> units = [
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter(4),
  ];

  @override
  State<StockField> createState() => _StockFieldState();
}

class _StockFieldState extends State<StockField> {
  late final _text = TextEditingController(text: widget.value);
  FocusNode? _own;
  FocusNode get _focus => widget.focusNode ?? (_own ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_selectAll);
  }

  void _selectAll() {
    if (_focus.hasFocus) {
      _text.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _text.text.length,
      );
    }
  }

  @override
  void didUpdateWidget(StockField old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _own)?.removeListener(_selectAll);
      _focus.addListener(_selectAll);
    }
    // « 10 $ partout », ou un prix unique tapé sur un autre niveau.
    if (widget.value != _text.text) {
      // Le curseur reste en fin : « 05 » devient « 5 », puis « 51 ».
      _text.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_selectAll);
    _own?.dispose();
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder edge(Color color, double width) => OutlineInputBorder(
      borderRadius: AppRadius.brMd,
      borderSide: BorderSide(color: color, width: width),
    );
    final rest = widget.invalid
        ? AppColors.error
        : widget.changed
        ? AppColors.gestureOk
        : AppColors.finCollectFieldBorder;
    final style = AppTypography.titleSmall.copyWith(
      color: AppColors.financeInk,
      fontWeight: FontWeight.w700,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Semantics(
      label: widget.semanticLabel,
      child: TextField(
        controller: _text,
        focusNode: _focus,
        enabled: widget.enabled,
        autofocus: widget.autofocus,
        textAlign: widget.align,
        inputFormatters: widget.formatters,
        keyboardType: TextInputType.numberWithOptions(decimal: widget.decimal),
        textInputAction: TextInputAction.next,
        onChanged: widget.onChanged,
        // Entrée ne perd pas le focus tant que l'appelant n'a pas choisi la
        // case suivante.
        onEditingComplete: widget.onEnter ?? () => _focus.nextFocus(),
        style: style,
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: widget.changed
              ? AppColors.gestureOkSoft
              : AppColors.surfaceRaised,
          hintText: widget.hint,
          hintStyle: style.copyWith(
            color: AppColors.textMuted,
            fontWeight: FontWeight.w500,
          ),
          // Toujours visible : `suffixText` disparaîtrait d'une case vide.
          suffixIconConstraints: const BoxConstraints(),
          suffixIcon: widget.suffix == null
              ? null
              : Padding(
                  padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
                  child: Text(
                    widget.suffix!,
                    style: style.copyWith(color: AppColors.textMutedAa),
                  ),
                ),
          constraints: BoxConstraints(
            minHeight: pointerTarget(context, AppDimensions.boutiqueStockField),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.md,
          ),
          border: edge(rest, 1),
          enabledBorder: edge(rest, 1),
          disabledBorder: edge(AppColors.border, 1),
          focusedBorder: edge(
            widget.invalid ? AppColors.error : AppColors.bleuArdoise,
            AppDimensions.boutiqueStockFieldRing,
          ),
        ),
      ),
    );
  }
}
