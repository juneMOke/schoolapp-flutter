import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/stats/results_podium_step.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/stats/results_rate_gauge.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le podium — deuxième, premier, troisième —, puis les rangs suivants sur
/// deux colonnes (R14, R19).
class ResultsTopStudents extends StatelessWidget {
  final List<ResultsStudent> students;
  final bool showClass;
  final int seuil;

  /// Toucher un élève ouvre son détail ; `null` : la liste ne s'ouvre pas.
  final ValueChanged<ResultsStudent>? onStudent;

  /// Les colonnes de la suite du podium quand la place est large.
  final int wideColumns;

  const ResultsTopStudents({
    super.key,
    required this.students,
    required this.showClass,
    required this.seuil,
    this.onStudent,
    this.wideColumns = 2,
  });

  static const _podium = 3;

  Widget _tap(BuildContext context, ResultsStudent s, Widget child) {
    final open = onStudent;
    if (open == null) return child;
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      excludeSemantics: true,
      onTap: () => open(s),
      label: l10n.rpvRow(
        s.fullName,
        s.place == null ? '—' : l10n.palmaresOrdinal(s.place!),
        l10n.rclPercent(ResultsFormat.whole(s.pourcentage)),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: AppRadius.brLg,
          onTap: () => open(s),
          child: child,
        ),
      ),
    );
  }

  Widget _next(BuildContext context, ResultsStudent s, {int? medal}) => _tap(
    context,
    s,
    _Next(student: s, medal: medal, showClass: showClass, seuil: seuil),
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final wide =
          constraints.maxWidth >= AppBreakpoints.resultsRankRowMin * scale;
      final podium =
          constraints.maxWidth >= AppBreakpoints.resultsPodiumMin * scale;
      final columns =
          constraints.maxWidth >= AppBreakpoints.palmaresPrizeFourMin * scale
          ? wideColumns
          : 2;
      final first = students.take(_podium).toList();
      final rest = students.skip(_podium).toList();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (podium && first.length == _podium)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, rank) in const [1, 0, 2].indexed) ...[
                    if (i > 0)
                      SizedBox(
                        width: wide ? AppDimensions.rdTilePad : AppSpacing.sm,
                      ),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          top: rank == 0
                              ? 0
                              : wide
                              ? AppDimensions.rdPodiumLift
                              : AppDimensions.rdPodiumLiftSmall,
                        ),
                        child: ResultsCascade(
                          index: i,
                          child: _tap(
                            context,
                            first[rank],
                            ResultsPodiumStep(
                              student: first[rank],
                              medal: rank + 1,
                              showClass: showClass,
                              compact: !wide,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            )
          else
            for (final (i, s) in first.indexed) _next(context, s, medal: i + 1),
          if (rest.isNotEmpty) ...[
            if (podium) const SizedBox(height: AppSpacing.lg),
            if (wide)
              for (var i = 0; i < rest.length; i += columns)
                Row(
                  children: [
                    for (var j = i; j < i + columns; j++) ...[
                      if (j > i) const SizedBox(width: AppSpacing.lg),
                      Expanded(
                        child: j < rest.length
                            ? _next(context, rest[j])
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                )
            else
              for (final s in rest) _next(context, s),
          ],
        ],
      );
    },
  );
}

class _Next extends StatelessWidget {
  final ResultsStudent student;
  final int? medal;
  final bool showClass;
  final int seuil;

  const _Next({
    required this.student,
    required this.showClass,
    required this.seuil,
    this.medal,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final delta = medal == null ? null : student.deltaPts;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppDimensions.rdNextRow),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: medal == null ? AppSpacing.sm : 0,
          vertical: medal == null ? AppSpacing.xs : AppSpacing.sm,
        ),
        child: Row(
          children: [
            if (medal != null)
              ResultsMedalAvatar(
                student: student,
                medal: medal!,
                size: AppDimensions.rdRingLevelCompact,
              )
            else ...[
              SizedBox(
                width: AppDimensions.rdNextRank,
                child: Text(
                  student.place == null
                      ? '—'
                      : l10n.rtbPodiumPlace('${student.place}'),
                  maxLines: 1,
                  style: AppTypography.resultsBannerControl.copyWith(
                    color: AppColors.textMutedAa,
                  ),
                ),
              ),
              resultsStudentAvatar(student, AppDimensions.rdNextAvatar),
            ],
            SizedBox(
              width: medal == null
                  ? AppDimensions.rdFriseGap
                  : AppDimensions.rdTilePad,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    student.fullName,
                    maxLines: medal == null ? 1 : 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.resultsBannerControl.copyWith(
                      color: AppColors.bleuProfond,
                    ),
                  ),
                  if (showClass && student.classe != null)
                    Text(
                      student.classe!,
                      style: AppTypography.rdMicro.copyWith(
                        color: AppColors.textMutedAa,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${ResultsFormat.whole(student.pourcentage)}%',
                  style: AppTypography.titleSmall.copyWith(
                    fontWeight: FontWeight.w700,
                    color: ResultsFormat.tone(student.pourcentage, seuil),
                  ),
                ),
                if (delta != null) ResultsTrendPill(delta: delta),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
