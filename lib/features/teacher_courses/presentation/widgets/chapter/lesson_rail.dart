import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/popins/chapter_lesson_row.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/chapter_sheet.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le sommaire des leçons et où en est chaque classe : une colonne à côté de
/// la leçon, ou des cartes qui défilent ([strip]).
class LessonRail extends StatefulWidget {
  final OpenChapter open;
  final ProgrammeLesson selected;
  final ValueChanged<ProgrammeLesson> onLesson;
  final bool strip;

  const LessonRail({
    super.key,
    required this.open,
    required this.selected,
    required this.onLesson,
    required this.strip,
  });

  @override
  State<LessonRail> createState() => _LessonRailState();
}

class _LessonRailState extends State<LessonRail> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
  }

  @override
  void didUpdateWidget(LessonRail old) {
    super.didUpdateWidget(old);
    if (old.selected.id != widget.selected.id || old.strip != widget.strip) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  double get _cardWidth =>
      AppDimensions.crsChLessonCard * MediaQuery.textScalerOf(context).scale(1);

  /// La carte choisie vient au milieu.
  void _reveal() {
    if (!mounted || !_scroll.hasClients) return;
    final rank = widget.open.chapter.lessons.indexOf(widget.selected);
    final position = _scroll.position;
    final width = _cardWidth;
    final target =
        rank * (width + AppSpacing.sm) -
        (position.viewportDimension - width) / 2;
    final offset = target.clamp(0.0, position.maxScrollExtent);
    if (etReduceMotion(context)) {
      _scroll.jumpTo(offset);
    } else {
      _scroll.animateTo(
        offset,
        duration: AppMotion.layout,
        curve: AppMotion.glide,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final lessons = widget.open.chapter.lessons;
    if (widget.strip) {
      return SingleChildScrollView(
        controller: _scroll,
        scrollDirection: Axis.horizontal,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm,
            children: [
              for (final (i, l) in lessons.indexed)
                SizedBox(width: _cardWidth, child: _item(i, l)),
            ],
          ),
        ),
      );
    }
    return Container(
      decoration: ResultsPanel.decoration(),
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          for (final (i, l) in lessons.indexed) _item(i, l),
          const Divider(height: AppSpacing.sm, color: AppColors.border),
          const Padding(
            padding: EdgeInsets.all(AppSpacing.sm),
            child: _Legend(),
          ),
        ],
      ),
    );
  }

  Widget _item(int index, ProgrammeLesson lesson) {
    final selected = lesson.id == widget.selected.id;
    final radius = BorderRadius.circular(AppDimensions.crsChoiceRadius);
    return Semantics(
      button: true,
      selected: selected,
      child: AnimatedContainer(
        duration: etDuration(context, AppMotion.layout),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.crsJnSoft
              : widget.strip
              ? AppColors.surfaceRaised
              : AppColors.surfaceRaised.withValues(alpha: 0),
          borderRadius: radius,
          border: Border.all(
            color: selected
                ? AppColors.bleuArdoise
                : widget.strip
                ? AppColors.border
                : AppColors.surfaceRaised.withValues(alpha: 0),
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: () => widget.onLesson(lesson),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.md,
                children: [
                  LessonNumber(index + 1, selected: selected),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.xs,
                      children: [
                        Text(
                          lesson.title,
                          style: AppTypography.labelLarge.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            for (final c in widget.open.classes)
                              LessonClassTag(
                                c,
                                lesson.of(c.id).progress,
                                strong: true,
                              ),
                          ],
                        ),
                      ],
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
}

/// Le numéro d'une leçon ou d'une section.
class LessonNumber extends StatelessWidget {
  final int number;
  final bool selected;

  const LessonNumber(this.number, {super.key, required this.selected});

  @override
  Widget build(BuildContext context) => Container(
    width: AppDimensions.crsChNumber,
    height: AppDimensions.crsChNumber,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: selected ? AppColors.bleuArdoise : AppColors.crsStat,
      borderRadius: AppRadius.brMd,
    ),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        '$number',
        style: AppTypography.labelLarge.copyWith(
          color: selected ? AppColors.textOnDark : AppColors.bleuArdoise,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.xs,
      children: [
        for (final (color, edge, label) in [
          (AppColors.vertSavane, AppColors.vertSavane, l10n.mcrLessonDone),
          (AppColors.orDoux, AppColors.orDoux, l10n.opgOngoing),
          (AppColors.surfaceRaised, AppColors.borderStrong, l10n.opgComing),
        ])
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.tight,
            children: [
              Container(
                width: AppDimensions.crsChLegendDot,
                height: AppDimensions.crsChLegendDot,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: AppRadius.brSm,
                  border: Border.all(color: edge),
                ),
              ),
              Flexible(
                child: Text(
                  label,
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
