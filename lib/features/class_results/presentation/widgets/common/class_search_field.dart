import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le champ de recherche de la page : à coins doux dans la liste, en pilule
/// dans le bandeau ([pill]).
class ClassSearchField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;
  final bool pill;

  const ClassSearchField({
    super.key,
    required this.controller,
    required this.hint,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.pill = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final height = pointerTarget(
      context,
      pill ? AppDimensions.rcvFinderHeight : AppDimensions.rcvSearchHeight,
    );
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: pill
          ? AppRadius.brPill
          : BorderRadius.circular(AppDimensions.rdFriseCellRadius),
      borderSide: BorderSide(color: color),
    );
    final text = AppTypography.resultsBannerText.copyWith(
      color: AppColors.textPrimary,
    );
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        enabled: enabled,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        textInputAction: TextInputAction.search,
        style: text,
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: pill ? AppColors.rdSheet : AppColors.surfaceRaised,
          hintText: hint,
          hintStyle: text.copyWith(color: AppColors.textMutedAa),
          constraints: BoxConstraints(minHeight: height),
          prefixIconConstraints: BoxConstraints(
            minWidth: AppDimensions.rdFilterHeight,
            minHeight: height,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            size: AppDimensions.rdMedallionIcon,
            color: AppColors.textMutedAa,
          ),
          suffixIconConstraints: BoxConstraints(minHeight: height),
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) => value.text.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    tooltip: l10n.selectSearchClear,
                    icon: const Icon(
                      Icons.close_rounded,
                      size: AppDimensions.rdMedallionIcon,
                    ),
                    color: AppColors.textMutedAa,
                    onPressed: () {
                      controller.clear();
                      onChanged?.call('');
                    },
                  ),
          ),
          contentPadding: const EdgeInsets.symmetric(
            vertical: AppDimensions.rdFriseGap,
          ),
          border: border(AppColors.rdSelectBorder),
          enabledBorder: border(AppColors.rdSelectBorder),
          disabledBorder: border(AppColors.rdNeutralCell),
          focusedBorder: border(AppColors.orDoux),
        ),
      ),
    );
  }
}
