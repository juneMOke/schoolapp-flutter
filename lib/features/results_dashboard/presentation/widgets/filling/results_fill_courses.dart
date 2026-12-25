import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/filling/results_fill_course_bits.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/filling/results_fill_course_tile.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_disclosure.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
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
            child: ResultsFillCourseTile(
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
        ResultsFillToggle(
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
                  ResultsFillChip(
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
