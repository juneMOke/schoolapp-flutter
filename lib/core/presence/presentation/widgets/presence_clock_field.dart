import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/presentation/clock_input_formatter.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// L'heure en grand, au centre d'une fenêtre de pointage. [label] n'est pas
/// dessiné : le titre de la fenêtre le dit déjà, la synthèse vocale le lit.
class PresenceClockField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? placeholder;
  final String? errorText;
  final bool readOnly;
  final ValueChanged<String> onChanged;

  const PresenceClockField({
    super.key,
    required this.controller,
    required this.label,
    required this.onChanged,
    this.placeholder,
    this.errorText,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    final digits = AppTypography.coteKeyCap.copyWith(
      color: AppColors.financeInk,
      fontSize: AppDimensions.presenceClockFont,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: AppRadius.brLg,
      borderSide: BorderSide(color: color),
    );
    return Semantics(
      label: label,
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        style: digits,
        inputFormatters: const [ClockInputFormatter()],
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: placeholder,
          hintStyle: digits.copyWith(color: AppColors.textMuted),
          errorText: errorText,
          errorMaxLines: 3,
          filled: true,
          fillColor: AppColors.surfaceRaised,
          enabledBorder: border(AppColors.border),
          focusedBorder: border(AppColors.bleuArdoise),
          errorBorder: border(AppColors.presenceMarkAbsentInk),
          focusedErrorBorder: border(AppColors.presenceMarkAbsentInk),
        ),
      ),
    );
  }
}
