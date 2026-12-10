import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';

/// L'en-tête d'un panneau d'onglet (Grille des notes, Lauréats par branche) :
/// médaillon bleu pâle, titre et sous-titre, gestes à droite (sous le texte
/// au téléphone), puis un filet (maquettes v-grille, v-branche).
class PalmaresPanelHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final List<Widget> actions;

  const PalmaresPanelHeader({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final compact = constraints.maxWidth < AppBreakpoints.palmaresCompactMax;
      final text = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: AppDimensions.rplClassMedallion,
            height: AppDimensions.rplClassMedallion,
            decoration: BoxDecoration(
              color: AppColors.bleuArdoiseSoft,
              borderRadius: BorderRadius.circular(
                AppDimensions.insPaveMedallionRadius,
              ),
              border: Border.all(color: AppColors.border),
            ),
            child: Icon(
              icon,
              size: AppDimensions.rplClassMedallionIcon,
              color: AppColors.bleuProfond,
            ),
          ),
          const SizedBox(width: AppDimensions.spacingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppDimensions.spacingXS),
                Text(
                  subtitle,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
      final gestures = Wrap(
        spacing: AppDimensions.spacingS,
        runSpacing: AppDimensions.spacingS,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: actions,
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (compact || actions.isEmpty) ...[
            text,
            if (actions.isNotEmpty) ...[
              const SizedBox(height: AppDimensions.spacingS),
              gestures,
            ],
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: text),
                const SizedBox(width: AppDimensions.spacingM),
                Flexible(child: gestures),
              ],
            ),
          const SizedBox(height: AppDimensions.spacingM),
          const Divider(
            height: AppDimensions.rtbDivider,
            thickness: AppDimensions.rtbDivider,
            color: AppColors.border,
          ),
        ],
      );
    },
  );
}
