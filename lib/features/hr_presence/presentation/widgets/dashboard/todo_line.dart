import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Une ligne : sous la souris, son fond bleuit et le chevron avance.
class TodoLine extends StatefulWidget {
  final IconData icon;
  final Color tone;
  final Color toneSoft;
  final String title;
  final String? detail;
  final VoidCallback onTap;

  const TodoLine({
    super.key,
    required this.icon,
    required this.tone,
    required this.toneSoft,
    required this.title,
    required this.detail,
    required this.onTap,
  });

  @override
  State<TodoLine> createState() => _TodoLineState();
}

class _TodoLineState extends State<TodoLine> {
  bool _hovered = false;
  bool _focused = false;

  void _onFocus(bool focused) => setState(
    () => _focused =
        focused &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional,
  );

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: widget.onTap,
        onHover: (hovered) => setState(() => _hovered = hovered),
        onFocusChange: _onFocus,
        hoverColor: Colors.transparent,
        focusColor: Colors.transparent,
        borderRadius: AppRadius.brMd,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Le fond déborde du texte, qui reste aligné sur le titre de la
            // carte.
            PositionedDirectional(
              start: -AppSpacing.sm,
              end: -AppSpacing.sm,
              top: 0,
              bottom: 0,
              child: AnimatedContainer(
                duration: etDuration(context, AppMotion.medium),
                decoration: BoxDecoration(
                  color: _hovered
                      ? AppColors.finFeesDateSoft
                      : AppColors.finFeesDateSoft.withValues(alpha: 0),
                  borderRadius: AppRadius.brMd,
                  border: _focused
                      ? Border.all(
                          color: AppColors.orDoux,
                          width: AppDimensions.motionFocusRing,
                        )
                      : null,
                ),
              ),
            ),
            _content(context),
          ],
        ),
      ),
    ),
  );

  Widget _content(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: AppDimensions.minTouchTarget),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Container(
            width: AppDimensions.hrPresDashTodoIcon,
            height: AppDimensions.hrPresDashTodoIcon,
            decoration: BoxDecoration(
              color: widget.toneSoft,
              borderRadius: AppRadius.brSm,
            ),
            child: Icon(widget.icon, size: AppSpacing.lg, color: widget.tone),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title,
                  style: AppTypography.finance.copyWith(
                    color: AppColors.financeInk,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (widget.detail case final detail?)
                  Text(
                    detail,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          AnimatedSlide(
            offset: Offset(_hovered ? 0.2 : 0, 0),
            duration: etReduceMotion(context)
                ? Duration.zero
                : AppMotion.medium,
            child: const Icon(
              Icons.chevron_right_rounded,
              size: AppSpacing.xl,
              color: AppColors.textMutedAa,
            ),
          ),
        ],
      ),
    ),
  );
}
