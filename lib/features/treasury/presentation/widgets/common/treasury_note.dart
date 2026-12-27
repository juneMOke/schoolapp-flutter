import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_tones.dart';

/// Un encadré de la trésorerie : une icône, une phrase (son début en gras),
/// un geste facultatif à droite, au ton de ce qu'il dit.
class TreasuryNote extends StatelessWidget {
  final IconData icon;
  final String? lead;
  final String text;
  final TreasuryTone tone;
  final Widget? action;

  const TreasuryNote({
    super.key,
    required this.icon,
    required this.text,
    required this.tone,
    this.lead,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final words = Row(
      children: [
        Icon(icon, size: AppDimensions.financeRowIconSize, color: tone.ink),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                if (lead case final lead?)
                  TextSpan(
                    text: '$lead ',
                    style: TextStyle(
                      color: tone.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                TextSpan(text: text),
              ],
            ),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: tone.soft,
        border: Border.all(color: tone.border),
        borderRadius: AppRadius.brMd,
      ),
      child: action == null
          ? words
          : LayoutBuilder(
              builder: (context, box) {
                // Trop étroit pour les deux : le geste passe dessous.
                if (box.maxWidth < AppDimensions.treasuryNoteInlineMin) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      words,
                      const SizedBox(height: AppSpacing.sm),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: action,
                      ),
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: words),
                    const SizedBox(width: AppSpacing.md),
                    action!,
                  ],
                );
              },
            ),
    );
  }
}
