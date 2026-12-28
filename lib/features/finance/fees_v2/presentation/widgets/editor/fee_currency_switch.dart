import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_type.dart';

/// « $ · dollars » / « FC · francs » : deux boutons, le choix en bleu
/// ardoise plein (une seule devise par frais, A6).
class FeeCurrencySwitch extends StatelessWidget {
  final String label;
  final String value;
  final List<(String, String)> options;
  final ValueChanged<String> onChanged;

  const FeeCurrencySwitch({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: FinFeesType.strong),
        const SizedBox(height: AppDimensions.finFeesPillPadV),
        Semantics(
          container: true,
          label: label,
          child: Row(
            children: [
              for (final (i, (code, text)) in options.indexed) ...[
                if (i > 0) const SizedBox(width: AppSpacing.tight),
                Expanded(child: _choice(code, text)),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _choice(String code, String text) {
    final on = code == value;
    // Chaque devise garde sa couleur : bleu les dollars, vert les francs.
    final tone = code == 'CDF' ? AppColors.finDashCdf : AppColors.bleuArdoise;
    return Semantics(
      selected: on,
      inMutuallyExclusiveGroup: true,
      child: OutlinedButton(
        onPressed: on ? () {} : () => onChanged(code),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, AppDimensions.finFeesEditorSwitch),
          backgroundColor: on ? tone : AppColors.surfaceRaised,
          foregroundColor: on ? AppColors.kubaBannerOn : AppColors.financeInk,
          side: BorderSide(color: on ? tone : AppColors.border),
          tapTargetSize: MaterialTapTargetSize.padded,
          visualDensity: VisualDensity.standard,
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.brMd),
          textStyle: FinFeesType.strong.copyWith(
            fontWeight: on ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}
