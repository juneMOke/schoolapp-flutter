import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Les faits d'une séance, deux par ligne : icône et libellé, puis la valeur.
class SessionFacts extends StatelessWidget {
  final List<(IconData, String, String)> facts;

  const SessionFacts({super.key, required this.facts});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide =
          constraints.maxWidth / MediaQuery.textScalerOf(context).scale(1) >=
          AppBreakpoints.timetableFactsTwoColMin;
      final width = wide
          ? (constraints.maxWidth - AppSpacing.sm) / 2
          : constraints.maxWidth;
      return Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          for (final (icon, label, value) in facts)
            Container(
              width: width.floorToDouble(),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: AppColors.surfaceRaised,
                borderRadius: AppRadius.brMd,
                border: Border.all(color: AppColors.border),
              ),
              child: MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      spacing: AppSpacing.xs,
                      children: [
                        Icon(
                          icon,
                          size: AppSpacing.md,
                          color: AppColors.textMuted,
                        ),
                        Expanded(
                          child: Text(
                            label,
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      value,
                      style: AppTypography.labelMedium.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );
}

/// Un intertitre terre cuite en capitales, et ce qu'il range à la ligne.
class SessionSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const SessionSection({
    super.key,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.md),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        Text(
          title.toUpperCase(),
          style: AppTypography.eyebrow.copyWith(color: AppColors.terreCuiteInk),
        ),
        Wrap(
          spacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: children,
        ),
      ],
    ),
  );
}

/// « Lun. 09:10 » : une séance du cours, pleine quand c'est celle montrée.
class SessionTimeChip extends StatelessWidget {
  final String label;
  final String spoken;
  final Color tone;
  final bool selected;
  final VoidCallback onTap;

  const SessionTimeChip({
    super.key,
    required this.label,
    required this.spoken,
    required this.tone,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: spoken,
    excludeSemantics: true,
    onTap: onTap,
    child: InkWell(
      onTap: onTap,
      borderRadius: AppRadius.brMd,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppDimensions.minTouchTarget,
          minWidth: AppDimensions.minTouchTarget,
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: selected ? tone : AppColors.surfaceRaised,
              borderRadius: AppRadius.brMd,
              border: Border.all(color: tone),
            ),
            child: Text(
              label,
              style: AppTypography.labelSmall.copyWith(
                color: selected ? AppColors.textOnDark : AppColors.bleuProfond,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
