import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Récapitulatif » : les choix, une dernière fois avant l'envoi.
class WizardRecap extends StatelessWidget {
  final List<(String, String)> facts;
  final String? note;

  const WizardRecap({super.key, required this.facts, this.note});

  @override
  Widget build(BuildContext context) => ResultsPanel(
    icon: Icons.checklist_rounded,
    tone: AppColors.vertSavane,
    toneSoft: AppColors.gestureOkSoft,
    title: AppLocalizations.of(context)!.payrollWizardRecap,
    subtitle: note,
    child: Wrap(
      spacing: AppSpacing.xl,
      runSpacing: AppSpacing.md,
      children: [
        for (final (label, value) in facts)
          ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: AppDimensions.payColFigure,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textMutedAa,
                  ),
                ),
                Text(
                  value,
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.financeInk,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}
