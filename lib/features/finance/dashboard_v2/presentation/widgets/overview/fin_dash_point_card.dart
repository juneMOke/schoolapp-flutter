import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Un point « À traiter » (R4) : liseré et médaillon de sa gravité, titre,
/// explication, et le lien vers la liste qui le compte.
class FinDashPoint {
  final IconData icon;
  final Color tone;
  final Color toneSoft;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onTap;

  const FinDashPoint({
    required this.icon,
    required this.tone,
    required this.toneSoft,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onTap,
  });
}

class FinDashPointCard extends StatelessWidget {
  final FinDashPoint point;

  const FinDashPointCard({super.key, required this.point});

  @override
  Widget build(BuildContext context) {
    final p = point;
    final action = p.actionLabel;
    final content = Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: AppDimensions.minTouchTarget - AppSpacing.sm,
            height: AppDimensions.minTouchTarget - AppSpacing.sm,
            decoration: BoxDecoration(
              color: p.toneSoft,
              borderRadius: AppRadius.brMd,
            ),
            child: Icon(
              p.icon,
              size: AppDimensions.detailMiniIconSize,
              color: p.tone,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.title,
                  style: AppTypography.titleSmall.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs / 2),
                Text(
                  p.body,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (action != null) ...[
            const SizedBox(width: AppSpacing.sm),
            // Sur téléphone, l'action se replie sur deux lignes plutôt que de
            // pousser le texte hors de la carte.
            Flexible(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      action,
                      textAlign: TextAlign.end,
                      style: AppTypography.labelLarge.copyWith(
                        color: AppColors.bleuProfond,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: AppDimensions.detailMiniIconSize,
                    color: AppColors.bleuProfond,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
    return Semantics(
      button: p.onTap != null,
      label: [p.title, p.body, ?action].join('. '),
      excludeSemantics: true,
      child: Material(
        color: AppColors.surfaceRaised,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.brMd,
          side: BorderSide(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: p.onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTarget,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: BorderDirectional(
                  start: BorderSide(
                    color: p.tone,
                    width: AppDimensions.finDashPointAccent,
                  ),
                ),
              ),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}
