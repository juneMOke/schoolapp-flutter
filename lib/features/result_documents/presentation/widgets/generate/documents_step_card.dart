import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_frame.dart';

/// Une des trois questions : sa pastille numérotée, son titre, sa réponse.
class DocumentsStepCard extends StatelessWidget {
  final int number;
  final String title;
  final String? note;
  final Widget child;

  const DocumentsStepCard({
    super.key,
    required this.number,
    required this.title,
    required this.child,
    this.note,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(
      ResultsHeroFrame.isNarrow(context)
          ? AppSpacing.lg
          : AppDimensions.docStepPad,
    ),
    decoration: documentsCard(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            ExcludeSemantics(
              child: Container(
                width: AppDimensions.docStepBadge,
                height: AppDimensions.docStepBadge,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.bleuProfond,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$number',
                  textScaler: TextScaler.noScaling,
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.orDoux,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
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
                      style: AppTypography.titleMedium.copyWith(
                        color: AppColors.bleuProfond,
                        fontWeight: FontWeight.w600,
                        height: 1.2,
                        letterSpacing: 0,
                      ),
                    ),
                  ),
                  if (note case final note?)
                    Text(
                      note,
                      style: AppTypography.rdCardNote.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.25,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.rdTilePad),
        child,
      ],
    ),
  );
}

/// Les cartes blanches de la page.
BoxDecoration documentsCard() => BoxDecoration(
  color: AppColors.surfaceRaised,
  borderRadius: BorderRadius.circular(AppDimensions.docCardRadius),
  border: Border.all(color: AppColors.border),
  boxShadow: const [
    BoxShadow(
      color: AppColors.rtbPanelShadow,
      blurRadius: AppDimensions.rtbPanelShadowBlur,
      offset: Offset(0, AppDimensions.rtbPanelShadowY),
    ),
  ],
);
