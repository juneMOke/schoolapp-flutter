import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_load.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/helpers/distribution_labels.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/class_marks.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les classes côte à côte, trois au plus ; empilées sous 760.
class ClassColumns extends StatelessWidget {
  final List<Widget> children;

  const ClassColumns({super.key, required this.children});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final narrow =
          MediaQuery.sizeOf(context).width < AppBreakpoints.detailCompactMax;
      final width = box.maxWidth;
      final fits = narrow || width < AppBreakpoints.clsRepColumnsTwoMin
          ? 1
          : width < AppBreakpoints.clsRepColumnsThreeMin
          ? 2
          : 3;
      final columns = math.max(1, math.min(fits, children.length));
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.gridGap,
        children: [
          for (var i = 0; i < children.length; i += columns)
            if (columns == 1)
              children[i]
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.gridGap,
                children: [
                  for (var j = i; j < i + columns; j++)
                    Expanded(
                      child: j < children.length
                          ? children[j]
                          : const SizedBox.shrink(),
                    ),
                ],
              ),
        ],
      );
    },
  );
}

/// Le cadre d'une classe. [lit] : elle va recevoir l'élève qu'on glisse.
class ClassPanel extends StatelessWidget {
  final Widget child;
  final bool lit;

  const ClassPanel({super.key, required this.child, this.lit = false});

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: etDuration(context, AppMotion.medium),
    curve: AppMotion.easeOut,
    transform: Matrix4.translationValues(
      0,
      lit && !etReduceMotion(context) ? -AppDimensions.motionHoverLift : 0,
      0,
    ),
    padding: const EdgeInsets.all(AppSpacing.gridGap),
    decoration: BoxDecoration(
      color: lit ? AppColors.gestureWarnSoft : AppColors.surfaceRaised,
      borderRadius: AppRadius.brCard,
      border: Border.all(color: lit ? AppColors.orDoux : AppColors.border),
      boxShadow: lit ? AppElevation.shadowRaised : AppElevation.shadowCard,
    ),
    child: child,
  );
}

/// La lettre, le nom et l'effectif d'une classe ; [detail] sous le nom.
class ClassHead extends StatelessWidget {
  final BoardClass classroom;
  final Color tone;
  final ClassLoad load;
  final Widget? detail;
  final bool single;
  final bool lit;

  const ClassHead({
    super.key,
    required this.classroom,
    required this.tone,
    required this.load,
    this.detail,
    this.single = false,
    this.lit = false,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    label: AppLocalizations.of(context)!.clsRepClassSemantics(
      classroom.name,
      load.total,
      AppLocalizations.of(context)!.clsRepSplit(load),
    ),
    excludeSemantics: true,
    child: Row(
      spacing: AppSpacing.sm,
      children: [
        ClassLetter(
          letter: classroom.letter,
          color: tone,
          icon: single ? Icons.grid_view_rounded : null,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                classroom.name,
                style: AppTypography.titleSmall.copyWith(
                  color: AppColors.financeInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
              ?detail,
            ],
          ),
        ),
        Text(
          '${load.total}',
          style: AppTypography.headlineMedium.copyWith(
            color: lit ? AppColors.gestureWarn : AppColors.financeInk,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    ),
  );
}
