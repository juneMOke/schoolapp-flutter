import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dashboard/todo_point_card.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_card_edge.dart';

/// Un point « À traiter » : bord de sa gravité, médaillon, phrase, et le lien
/// au bout — réduit à sa flèche quand la carte est étroite.
class ExpenseTodoCard extends StatelessWidget {
  final TodoPoint point;
  final bool narrow;

  const ExpenseTodoCard({super.key, required this.point, required this.narrow});

  @override
  Widget build(BuildContext context) {
    final p = point;
    final action = p.actionLabel;
    final link = action == null
        ? null
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!narrow) ...[
                Text(
                  action,
                  style: AppTypography.depControl.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.bleuArdoise,
                  ),
                ),
                const SizedBox(width: AppSpacing.tight),
              ],
              const Icon(
                Icons.arrow_forward_rounded,
                size: AppDimensions.depTileIcon,
                color: AppColors.bleuArdoise,
              ),
            ],
          );
    return Semantics(
      button: p.onTap != null,
      onTap: p.onTap,
      label: [p.title, p.body, ?action].join('. '),
      excludeSemantics: true,
      child: CustomPaint(
        foregroundPainter: ExpenseCardEdge(
          color: p.tone,
          radius: AppRadius.brMd,
        ),
        child: Material(
          color: AppColors.surfaceRaised,
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.brMd,
            side: BorderSide(color: AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: p.onTap,
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppDimensions.depTdbCardPad,
                AppSpacing.md,
                AppDimensions.depTdbCardPad,
                AppSpacing.md,
              ),
              child: Row(
                children: [
                  Container(
                    width: AppDimensions.depTdbMarkIcon,
                    height: AppDimensions.depTdbMarkIcon,
                    decoration: BoxDecoration(
                      color: p.toneSoft,
                      borderRadius: AppRadius.brMd,
                    ),
                    child: Icon(
                      p.icon,
                      size: AppDimensions.depTdbHeadGlyph,
                      color: p.tone,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.title,
                          style: AppTypography.depTdbTitle.copyWith(
                            fontSize: 13.5,
                            height: 1.4,
                            color: AppColors.financeInk,
                          ),
                        ),
                        Text(
                          p.body,
                          style: AppTypography.depControl.copyWith(
                            fontWeight: FontWeight.w400,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (link != null) ...[
                    const SizedBox(width: AppSpacing.sm),
                    link,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
