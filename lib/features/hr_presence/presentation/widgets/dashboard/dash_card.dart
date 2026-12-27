import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Une carte du poste de pilotage : médaillon, titre, phrase, un geste ou un
/// nombre à droite, puis le contenu. Sans filet, à la différence des panneaux
/// de la période.
class DashCard extends StatelessWidget {
  final IconData icon;
  final Color tone;
  final Color toneSoft;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;

  const DashCard({
    super.key,
    required this.icon,
    required this.tone,
    required this.toneSoft,
    required this.title,
    required this.child,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.lg),
    decoration: BoxDecoration(
      color: AppColors.surfaceRaised,
      borderRadius: AppRadius.brCard,
      border: Border.all(color: AppColors.border),
      boxShadow: AppElevation.shadowCard,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: AppDimensions.hrPresDashCardIcon,
              height: AppDimensions.hrPresDashCardIcon,
              decoration: BoxDecoration(
                color: toneSoft,
                borderRadius: AppRadius.brSm,
              ),
              child: Icon(icon, size: AppSpacing.lg, color: tone),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: AppTypography.titleSmall.copyWith(
                        color: AppColors.financeInk,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (subtitle case final text?)
                    Text(
                      text,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            if (trailing case final widget?) ...[
              const SizedBox(width: AppSpacing.sm),
              widget,
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        child,
      ],
    ),
  );
}

/// « Aujourd'hui » / « Sur la période · … » : dit de quel temps parlent les
/// cartes qui suivent.
class DashSectionTitle extends StatelessWidget {
  final String text;

  const DashSectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text,
      style: AppTypography.titleMedium.copyWith(color: AppColors.financeInk),
    ),
  );
}
