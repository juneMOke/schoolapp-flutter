import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Un nombre dans une ligne de tableau (montant, part). Il suit la valeur
/// calculée tant qu'on n'y tape pas ; quitter la case remet la valeur bornée.
class WizardField extends StatefulWidget {
  /// La valeur, telle qu'elle s'écrit.
  final String text;
  final String suffix;
  final String semanticsLabel;
  final double width;
  final ValueChanged<String> onChanged;

  /// Faux : la case ne s'écrit pas (agent décoché).
  final bool enabled;

  const WizardField({
    super.key,
    required this.text,
    required this.suffix,
    required this.semanticsLabel,
    required this.onChanged,
    this.width = AppDimensions.payWizardField,
    this.enabled = true,
  });

  @override
  State<WizardField> createState() => _WizardFieldState();
}

class _WizardFieldState extends State<WizardField> {
  late final _controller = TextEditingController(text: widget.text);
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  void _onFocus() {
    if (_focus.hasFocus) {
      _controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _controller.text.length,
      );
    } else if (_controller.text != widget.text) {
      _controller.text = widget.text;
    }
  }

  @override
  void didUpdateWidget(WizardField old) {
    super.didUpdateWidget(old);
    if (!_focus.hasFocus && _controller.text != widget.text) {
      _controller.text = widget.text;
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
    width: widget.width,
    padding: const EdgeInsetsDirectional.only(start: AppSpacing.sm),
    child: Semantics(
      label: widget.semanticsLabel,
      child: TextField(
        controller: _controller,
        focusNode: _focus,
        enabled: widget.enabled,
        textAlign: TextAlign.end,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textInputAction: TextInputAction.next,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9.,\s\u00A0\u202F]')),
        ],
        onChanged: widget.onChanged,
        style: AppTypography.labelLarge.copyWith(
          color: AppColors.financeInk,
          fontWeight: FontWeight.w700,
        ),
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: widget.enabled
              ? AppColors.surfaceRaised
              : AppColors.surfaceAlt,
          suffixText: widget.suffix,
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.md,
          ),
          border: const OutlineInputBorder(borderRadius: AppRadius.brMd),
          enabledBorder: const OutlineInputBorder(
            borderRadius: AppRadius.brMd,
            borderSide: BorderSide(color: AppColors.finCollectFieldBorder),
          ),
        ),
      ),
    ),
  );
}
