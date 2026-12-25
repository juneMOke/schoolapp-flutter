import 'package:flutter/material.dart';
import 'package:dartz/dartz.dart' show Either;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_rate_tone.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_dashboard_skeletons.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_school.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/repositories/results_dashboard_repository.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_dashboard_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_time_label.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_dialog.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/states/results_dashboard_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

const _rowLine = Divider(
  height: 1,
  thickness: 1,
  indent: AppSpacing.md,
  endIndent: AppSpacing.md,
  color: AppColors.rdRowLine,
);

/// La moyenne par cours du périmètre, du plus faible au plus fort (R15).
Future<void> showResultsCourses(
  BuildContext context,
  ResultsDashboard dashboard,
) async {
  final year = context.read<ResultsDashboardCubit>().state.academicYearId;
  if (year == null) return;
  await ResultsBoardDialog.show<void>(
    context,
    (_) => _CoursesDialog(academicYearId: year, dashboard: dashboard),
  );
}

class _CoursesDialog extends StatefulWidget {
  final String academicYearId;
  final ResultsDashboard dashboard;

  const _CoursesDialog({required this.academicYearId, required this.dashboard});

  @override
  State<_CoursesDialog> createState() => _CoursesDialogState();
}

class _CoursesDialogState extends State<_CoursesDialog> {
  late Future<Either<Failure, List<ResultsCourseAverage>>> _courses = _load();

  Future<Either<Failure, List<ResultsCourseAverage>>> _load() =>
      getIt<ResultsDashboardRepository>().courses(
        widget.academicYearId,
        widget.dashboard.entete.question,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final header = widget.dashboard.entete;
    return ResultsBoardDialog(
      eyebrow: resultsTimeLabel(widget.dashboard),
      title: l10n.rdListCourses(header.scopeLibelle),
      subtitle: l10n.rdListCoursesHint(header.seuil),
      child: SingleChildScrollView(
        child: FutureBuilder(
          future: _courses,
          builder: (context, snapshot) {
            final result = snapshot.data;
            if (result == null ||
                snapshot.connectionState != ConnectionState.done) {
              return const Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: EteeloBarRowsSkeleton(rows: 6),
              );
            }
            return result.fold(
              (failure) => Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: ResultsDashboardErrorState(
                  failure: failure,
                  onRetry: () => setState(() => _courses = _load()),
                ),
              ),
              (courses) => courses.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Text(l10n.rdNoCourses),
                    )
                  : ResultsBoardListCard(
                      child: Column(
                        children: [
                          for (final (i, c) in courses.indexed) ...[
                            if (i > 0) _rowLine,
                            _course(l10n, c, header.seuil),
                          ],
                        ],
                      ),
                    ),
            );
          },
        ),
      ),
    );
  }

  Widget _course(AppLocalizations l10n, ResultsCourseAverage c, int seuil) =>
      ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppDimensions.rdRowEye),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.rdTabPad,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            children: [
              Expanded(
                flex: 5,
                child: Text(
                  c.libelle,
                  style: AppTypography.resultsBannerControl.copyWith(
                    color: AppColors.bleuProfond,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                flex: 4,
                child: ResultsGauge(
                  percent: c.moyenne,
                  color: resultsRateTone(c.moyenne, seuil),
                  track: AppColors.rdNeutralSoft,
                  height: AppDimensions.rdShareBar,
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: AppDimensions.rdRowPercent,
                ),
                child: Text(
                  '${ResultsFormat.whole(c.moyenne)} %',
                  textAlign: TextAlign.end,
                  style: AppTypography.titleSmall.copyWith(
                    color: AppColors.bleuProfond,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Text(
                l10n.rdPassShort(ResultsFormat.whole(c.tauxReussite)),
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textMutedAa,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      );
}
