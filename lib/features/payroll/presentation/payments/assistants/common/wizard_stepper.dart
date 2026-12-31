import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Une étape : son nom, et sa forme courte au téléphone.
typedef WizardStep = ({String label, String short});

/// Les pas numérotés sur la tête sombre : faits en vert, le courant en or.
class WizardStepper extends StatelessWidget {
  final List<WizardStep> steps;
  final int current;

  const WizardStepper({super.key, required this.steps, required this.current});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final short = box.maxWidth < AppBreakpoints.dataTableCardsMax;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (index, step) in steps.indexed)
            Expanded(
              child: Column(
                spacing: AppSpacing.xs,
                children: [
                  Row(
                    children: [
                      _line(
                        context,
                        hidden: index == 0,
                        done: index <= current,
                      ),
                      _dot(context, index),
                      _line(
                        context,
                        hidden: index == steps.length - 1,
                        done: index < current,
                      ),
                    ],
                  ),
                  Text(
                    short ? step.short : step.label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelSmall.copyWith(
                      color: index == current
                          ? AppColors.kubaBannerOn
                          : AppColors.kubaBannerOnMuted,
                      fontWeight: index == current ? FontWeight.w700 : null,
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
    },
  );

  Widget _line(
    BuildContext context, {
    required bool hidden,
    required bool done,
  }) => Expanded(
    child: AnimatedContainer(
      duration: etDuration(context, AppMotion.standard),
      height: AppDimensions.payStepLine,
      color: hidden
          ? Colors.transparent
          : done
          ? AppColors.orDoux
          : AppColors.kubaBannerTileHover,
    ),
  );

  Widget _dot(BuildContext context, int index) {
    final done = index < current;
    final now = index == current;
    return AnimatedContainer(
      duration: etDuration(context, AppMotion.standard),
      width: AppDimensions.payWizardStep,
      height: AppDimensions.payWizardStep,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done
            ? AppColors.vertSavane
            : now
            ? AppColors.orDoux
            : AppColors.kubaBannerTileHover,
        boxShadow: now
            ? [
                BoxShadow(
                  color: AppColors.orDoux.withValues(alpha: 0.35),
                  spreadRadius: AppSpacing.xs,
                ),
              ]
            : null,
      ),
      child: done
          ? const Icon(
              Icons.check_rounded,
              size: AppSpacing.lg,
              color: AppColors.textOnDark,
            )
          : MediaQuery.withNoTextScaling(
              child: Text(
                '${index + 1}',
                style: AppTypography.labelLarge.copyWith(
                  color: now ? AppColors.financeInk : AppColors.kubaBannerOn,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
    );
  }
}
