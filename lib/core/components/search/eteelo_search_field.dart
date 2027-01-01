import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';

/// Le champ de recherche arrondi de la page (spec §4.9) : loupe, texte,
/// croix pour effacer. Hauteur ≥ 48 dp.
class EteeloSearchField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hint;
  final String clearLabel;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;

  /// Le fond sable de « Chercher dans la classe » ; blanc sinon.
  final bool filled;

  /// Les coins du champ ; `null` — le défaut — : la pilule des Résultats.
  /// L'Encaissement l'aligne sur ses sélecteurs (`AppRadius.brSm`).
  final BorderRadius? radius;

  /// Hauteur imposée, la même sur poste et sur tablette ; `null` — le
  /// défaut — : celle de la densité de l'appareil.
  final double? height;

  const EteeloSearchField({
    super.key,
    required this.controller,
    required this.hint,
    required this.clearLabel,
    required this.onChanged,
    this.focusNode,
    this.onSubmitted,
    this.enabled = true,
    this.filled = false,
    this.radius,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final radius =
        this.radius ?? BorderRadius.circular(AppDimensions.rtbChipRadius);
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: color),
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppDimensions.rtbPillHeight),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        enabled: enabled,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        textInputAction: TextInputAction.search,
        style: AppTextStyles.body.copyWith(color: AppColors.textPrimary),
        decoration: InputDecoration(
          isDense: true,
          visualDensity: height == null ? null : VisualDensity.standard,
          constraints: height == null
              ? null
              : BoxConstraints(minHeight: height!),
          prefixIconConstraints: height == null
              ? null
              : BoxConstraints(minWidth: height!, minHeight: height!),
          filled: true,
          fillColor: filled ? AppColors.surfaceAlt : AppColors.surfaceRaised,
          hintText: hint,
          hintStyle: AppTextStyles.body.copyWith(color: AppColors.textMuted),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.textMuted,
            size: AppDimensions.detailHeaderIconSize - AppDimensions.spacingXS,
          ),
          suffixIconConstraints: height == null
              ? null
              : BoxConstraints(minHeight: height!, maxHeight: height!),
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) => value.text.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    tooltip: clearLabel,
                    icon: const Icon(Icons.close_rounded),
                    color: AppColors.textMuted,
                    onPressed: () {
                      controller.clear();
                      onChanged('');
                    },
                  ),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingM,
            vertical: AppDimensions.spacingS + AppDimensions.spacingXS,
          ),
          border: border(AppColors.rtbPicker),
          enabledBorder: border(
            filled ? AppColors.surfaceAlt : AppColors.rtbPicker,
          ),
          disabledBorder: border(AppColors.surfaceAlt),
          focusedBorder: border(AppColors.bleuArdoise),
        ),
      ),
    );
  }
}
