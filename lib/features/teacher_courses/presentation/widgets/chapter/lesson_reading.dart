import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/lesson_block.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/widgets/chapter/lesson_blocks.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/widgets/chapter/lesson_rail.dart';

/// Un titre et les blocs qui le suivent ; [title] nul : ce qui vient avant le
/// premier titre.
typedef LessonSection = ({String? title, List<(LessonBlock, int)> blocks});

/// Les sections d'un contenu. Les exercices se comptent sur toute la leçon.
List<LessonSection> lessonSections(List<LessonBlock> blocks) {
  final sections = <LessonSection>[];
  var exercise = 0;
  for (final b in blocks) {
    if (b.type == LessonBlockType.title) {
      sections.add((title: b.text, blocks: []));
      continue;
    }
    if (sections.isEmpty) sections.add((title: null, blocks: []));
    if (b.type == LessonBlockType.exercise) exercise++;
    sections.last.blocks.add((b, exercise));
  }
  return sections;
}

/// Le contenu d'une leçon, section par section ; les puces y mènent.
class LessonReading extends StatefulWidget {
  final List<LessonBlock> blocks;

  const LessonReading(this.blocks, {super.key});

  @override
  State<LessonReading> createState() => _LessonReadingState();
}

class _LessonReadingState extends State<LessonReading> {
  final _keys = <int, GlobalKey>{};
  int _at = 0;

  void _go(int rank, int index) {
    setState(() => _at = rank);
    final target = _keys[index]?.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: etDuration(context, AppMotion.layout),
      curve: AppMotion.glide,
    );
  }

  @override
  Widget build(BuildContext context) {
    final sections = lessonSections(widget.blocks);
    final titled = [
      for (final (i, s) in sections.indexed)
        if (s.title != null) (i, s.title!),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (titled.length > 1)
          DecoratedBox(
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                spacing: AppSpacing.xs,
                children: [
                  for (final (rank, (i, title)) in titled.indexed)
                    _chip(rank, i, title),
                ],
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: LayoutBuilder(
            builder: (context, box) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.xl,
              children: [
                for (final (i, s) in sections.indexed)
                  _section(
                    i,
                    titled.indexWhere((t) => t.$1 == i) + 1,
                    s,
                    indent: box.maxWidth >= AppBreakpoints.dialogCompactMax,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _chip(int rank, int index, String title) {
    final selected = rank == _at;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.bleuArdoise : AppColors.surfaceRaised,
        borderRadius: AppRadius.brMd,
        child: InkWell(
          borderRadius: AppRadius.brMd,
          onTap: () => _go(rank, index),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Row(
                spacing: AppSpacing.sm,
                children: [
                  LessonNumber(rank + 1, selected: selected),
                  Text(
                    title,
                    style: AppTypography.labelLarge.copyWith(
                      color: selected
                          ? AppColors.textOnDark
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _section(
    int index,
    int number,
    LessonSection s, {
    required bool indent,
  }) => Column(
    key: _keys.putIfAbsent(index, GlobalKey.new),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.md,
    children: [
      if (s.title case final title?)
        Row(
          spacing: AppSpacing.md,
          children: [
            Container(
              width: AppDimensions.crsChNumber,
              height: AppDimensions.crsChNumber,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.bleuProfond,
                borderRadius: AppRadius.brMd,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$number',
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.orDoux,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: AppTypography.rdSerif.copyWith(
                    color: AppColors.bleuProfond,
                  ),
                ),
              ),
            ),
          ],
        ),
      for (final (block, exercise) in s.blocks)
        Padding(
          key: ValueKey(block.id),
          padding: EdgeInsetsDirectional.only(
            start: indent && s.title != null
                ? AppDimensions.crsChNumber + AppSpacing.md
                : 0,
          ),
          child: LessonBlockView(block, exercise: exercise),
        ),
    ],
  );
}
