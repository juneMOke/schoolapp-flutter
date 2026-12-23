import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_disclosure.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_filling.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les cours d'une classe à qui il manque des notes (R8, R9) : ceux sans
/// aucune note d'abord, dépliables sur les élèves concernés.
class ResultsFillCourses extends StatefulWidget {
  final List<ResultsCourseFill> courses;

  /// Les cours complets, repliés sous la liste (vue d'une classe).
  final bool showComplete;

  const ResultsFillCourses({
    super.key,
    required this.courses,
    this.showComplete = false,
  });

  @override
  State<ResultsFillCourses> createState() => _ResultsFillCoursesState();
}

class _ResultsFillCoursesState extends State<ResultsFillCourses> {
  late final _todo = widget.courses.where((c) => !c.isComplete).toList();
  late final _done = widget.courses.where((c) => c.isComplete).toList();

  /// Le premier cours incomplet s'ouvre de lui-même : dans un cours vide,
  /// tous les élèves manquent, la liste n'apprend rien.
  late final Set<String> _open = {
    ?_todo.where((c) => !c.empty).firstOrNull?.courseId,
  };
  late bool _doneOpen = _todo.isEmpty;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, c) in _todo.indexed)
        Padding(
          padding: EdgeInsets.only(top: i == 0 ? 0 : AppSpacing.sm),
          child: ResultsCascade(
            index: i,
            child: _Course(
              course: c,
              open: _open.contains(c.courseId),
              onToggle: () => setState(
                () => _open.contains(c.courseId)
                    ? _open.remove(c.courseId)
                    : _open.add(c.courseId),
              ),
            ),
          ),
        ),
      if (widget.showComplete && _done.isNotEmpty) ...[
        if (_todo.isNotEmpty) const SizedBox(height: AppSpacing.sm),
        _complete(context),
      ],
    ],
  );

  Widget _complete(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.rdReadyWash,
      borderRadius: AppRadius.brMd,
      border: Border.all(color: AppColors.rdReadyLine),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Toggle(
          open: _doneOpen,
          onTap: () => setState(() => _doneOpen = !_doneOpen),
          child: Row(
            children: [
              const Icon(
                Icons.check_circle_outline_rounded,
                size: AppSpacing.lg,
                color: AppColors.rdReadyInk,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  AppLocalizations.of(context)!.rdCompleteCourses(_done.length),
                  style: AppTypography.resultsBannerControl.copyWith(
                    color: AppColors.rdReadyInk,
                  ),
                ),
              ),
            ],
          ),
        ),
        EteeloDisclosure(
          open: _doneOpen,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDimensions.rdTilePad,
              0,
              AppDimensions.rdTilePad,
              AppSpacing.md,
            ),
            child: Wrap(
              spacing: AppSpacing.tight,
              runSpacing: AppSpacing.tight,
              children: [
                for (final c in _done)
                  _Chip(
                    text: c.label,
                    fill: AppColors.surfaceRaised,
                    line: AppColors.rdReadyLine,
                    ink: AppColors.rtbUpInk,
                  ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _Course extends StatelessWidget {
  final ResultsCourseFill course;
  final bool open;
  final VoidCallback onToggle;

  const _Course({
    required this.course,
    required this.open,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = course.empty ? AppColors.rdLate : AppColors.rdAlmost;
    final compact =
        MediaQuery.sizeOf(context).width < AppBreakpoints.dataTableCardsMax;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.rdNeutralCell),
      ),
      // La bande colorée se peint dans le contenu rogné : un bord de deux
      // couleurs ne se combine pas avec un rayon.
      child: ClipRRect(
        borderRadius: AppRadius.brMd,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: color, width: AppDimensions.rdCourseEdge),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Toggle(
                open: open,
                onTap: onToggle,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            course.label,
                            style: AppTypography.titleSmall.copyWith(
                              color: AppColors.bleuProfond,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            course.teacher ?? l10n.rdNoTeacher,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textMutedAa,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    SizedBox(
                      width: compact
                          ? AppDimensions.rdCourseGaugeCompact
                          : AppDimensions.rdCourseGauge,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            course.empty
                                ? l10n.rdNoMarkTitle
                                : '${course.filled} / ${course.expected}',
                            textAlign: TextAlign.end,
                            style: AppTypography.labelMedium.copyWith(
                              fontWeight: FontWeight.w700,
                              color: course.empty
                                  ? AppColors.rdLateInk
                                  : AppColors.rdAlmostInk,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          ResultsGauge(
                            percent: course.expected == 0
                                ? null
                                : 100 * course.filled / course.expected,
                            color: color,
                            track: AppColors.rdNeutralSoft,
                            height: AppDimensions.rdCourseGaugeHeight,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              EteeloDisclosure(
                open: open,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppDimensions.rdTilePad,
                    0,
                    AppDimensions.rdTilePad,
                    AppSpacing.md,
                  ),
                  child: Wrap(
                    spacing: AppSpacing.tight,
                    runSpacing: AppSpacing.tight,
                    children: [
                      for (final s in course.studentsWithout)
                        _Chip(
                          text: s.fullName,
                          fill: AppColors.rtbLateSurface,
                          line: AppColors.rdAlmostLine,
                          ink: AppColors.textPrimary,
                          avatar: PersonAvatar(
                            firstName: s.nom,
                            lastName: s.prenom ?? s.postnom ?? '',
                            personId: s.studentId,
                            size: AppDimensions.rdChipAvatar,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// La ligne qui déplie : toute sa largeur, et la flèche qui se retourne.
class _Toggle extends StatelessWidget {
  final bool open;
  final VoidCallback onTap;
  final Widget child;

  const _Toggle({required this.open, required this.onTap, required this.child});

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    expanded: open,
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.rdTilePad,
              vertical: AppSpacing.sm + 1,
            ),
            child: Row(
              children: [
                Expanded(child: child),
                const SizedBox(width: AppSpacing.md),
                AnimatedRotation(
                  turns: open ? 0.5 : 0,
                  duration: resultsMotion(context)
                      ? AppMotion.chevronTurn
                      : Duration.zero,
                  child: const Icon(
                    Icons.expand_more_rounded,
                    size: AppSpacing.xl,
                    color: AppColors.textSecondary,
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

class _Chip extends StatelessWidget {
  final String text;
  final Color fill;
  final Color line;
  final Color ink;
  final Widget? avatar;

  const _Chip({
    required this.text,
    required this.fill,
    required this.line,
    required this.ink,
    this.avatar,
  });

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: fill,
      borderRadius: AppRadius.brPill,
      border: Border.all(color: line),
    ),
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        avatar == null ? AppSpacing.sm + 2 : AppSpacing.xs - 1,
        AppSpacing.xs - 1,
        AppSpacing.sm + 2,
        AppSpacing.xs - 1,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (avatar != null) ...[
            avatar!,
            const SizedBox(width: AppSpacing.tight),
          ],
          Flexible(
            child: Text(
              text,
              style: AppTypography.bodySmall.copyWith(
                color: ink,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
