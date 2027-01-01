import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// « Générer {n} pages » : monte de 2 px et s'éclaire au survol, s'enfonce à
/// l'appui.
class DocumentsCta extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  const DocumentsCta({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  @override
  State<DocumentsCta> createState() => _DocumentsCtaState();
}

class _DocumentsCtaState extends State<DocumentsCta> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final motion = resultsMotion(context);
    final lift = _hovered && enabled && motion && !_pressed;
    const radius = BorderRadius.all(
      Radius.circular(AppDimensions.docCtaRadius),
    );
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      excludeSemantics: true,
      onTap: widget.onPressed,
      child: AnimatedScale(
        scale: _pressed && motion ? AppDimensions.docCtaPressed : 1,
        duration: AppMotion.micro,
        child: AnimatedContainer(
          duration: motion ? AppMotion.fast : Duration.zero,
          transform: Matrix4.translationValues(
            0,
            lift ? -AppDimensions.docCtaLift : 0,
            0,
          ),
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: enabled
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: AppColors.docCta,
                  )
                : null,
            color: enabled ? null : AppColors.rdMedallionBorder,
            boxShadow: enabled
                ? const [
                    BoxShadow(
                      color: AppColors.docCtaShadow,
                      blurRadius: AppSpacing.lg,
                      offset: Offset(0, AppSpacing.tight),
                    ),
                  ]
                : null,
          ),
          child: ResultsShine(
            onHover: true,
            radius: AppDimensions.docCtaRadius,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: radius,
                onTap: widget.onPressed,
                onHover: (v) => setState(() => _hovered = v),
                onHighlightChanged: (v) => setState(() => _pressed = v),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppDimensions.docCtaHeight,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          widget.icon,
                          size: AppDimensions.rdTabIcon,
                          color: enabled
                              ? AppColors.surfaceRaised
                              : AppColors.textSecondary,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Flexible(
                          child: Text(
                            widget.label,
                            textAlign: TextAlign.center,
                            style: AppTypography.rdTab.copyWith(
                              color: enabled
                                  ? AppColors.surfaceRaised
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
