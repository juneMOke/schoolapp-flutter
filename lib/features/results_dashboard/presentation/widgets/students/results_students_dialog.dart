import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_dashboard_skeletons.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/repositories/results_dashboard_repository.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_students_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_button.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_dialog.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/states/results_dashboard_error_state.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/stats/results_rate_gauge.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La liste des élèves derrière un chiffre (réussite, proches, « sous 50 % »,
/// en baisse, une classe) — sur la même question que la page, page par page.
class ResultsStudentsDialog extends StatelessWidget {
  final String eyebrow;
  final String title;
  final bool showDelta;
  final int seuil;

  const ResultsStudentsDialog({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.showDelta,
    required this.seuil,
  });

  static Future<void> show(
    BuildContext context, {
    required String academicYearId,
    required ResultsQuestion question,
    required ResultsStudentFilter filter,
    required String eyebrow,
    required String title,
    required int seuil,
  }) => ResultsBoardDialog.show<void>(
    context,
    (_) => BlocProvider(
      create: (_) => ResultsStudentsCubit(
        repository: getIt<ResultsDashboardRepository>(),
        academicYearId: academicYearId,
        question: question,
        filter: filter,
      )..load(),
      child: ResultsStudentsDialog(
        eyebrow: eyebrow,
        title: title,
        showDelta: filter.isDropping,
        seuil: seuil,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const pad = EdgeInsets.all(AppSpacing.lg);
    return BlocBuilder<ResultsStudentsCubit, ResultsStudentsState>(
      builder: (context, state) => ResultsBoardDialog(
        eyebrow: eyebrow,
        title: title,
        subtitle: state.status == ResultsStudentsStatus.success
            ? l10n.rdStudentsCount(state.total)
            : null,
        child: switch (state.status) {
          ResultsStudentsStatus.loading => const SingleChildScrollView(
            padding: pad,
            child: EteeloBarRowsSkeleton(rows: 6),
          ),
          ResultsStudentsStatus.failure => SingleChildScrollView(
            padding: pad,
            child: ResultsDashboardErrorState(
              failure: state.failure!,
              onRetry: () => context.read<ResultsStudentsCubit>().load(),
            ),
          ),
          _ when state.eleves.isEmpty => SingleChildScrollView(
            padding: pad,
            child: EteeloEmptyResult(
              medallionIcon: Icons.people_outline,
              label: l10n.rtbStudentsEmptyTitle,
              description: l10n.rtbStudentsEmptyMessage(
                ResultsUnitScope.of(context),
              ),
            ),
          ),
          _ => _List(state: state, showDelta: showDelta, seuil: seuil),
        },
      ),
    );
  }
}

class _List extends StatelessWidget {
  final ResultsStudentsState state;
  final bool showDelta;
  final int seuil;

  const _List({
    required this.state,
    required this.showDelta,
    required this.seuil,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ResultsBoardListCard(
      child: ListView.separated(
        shrinkWrap: true,
        itemCount: state.eleves.length + (state.hasMore ? 1 : 0),
        separatorBuilder: (_, _) => const Divider(
          height: 1,
          thickness: 1,
          indent: AppSpacing.md,
          endIndent: AppSpacing.md,
          color: AppColors.rdRowLine,
        ),
        itemBuilder: (context, i) => i < state.eleves.length
            ? _Row(student: state.eleves[i], showDelta: showDelta, seuil: seuil)
            : Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Center(
                  child: ResultsBoardButton(
                    icon: Icons.expand_more_rounded,
                    label: state.loadingMore
                        ? l10n.rtbStudentsLoading
                        : l10n.rtbStudentsMore,
                    onPressed: state.loadingMore
                        ? null
                        : () => context.read<ResultsStudentsCubit>().more(),
                  ),
                ),
              ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final ResultsStudent student;
  final bool showDelta;
  final int seuil;

  const _Row({
    required this.student,
    required this.showDelta,
    required this.seuil,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final place = student.place;
    final where = [
      student.classe,
      student.niveau,
    ].whereType<String>().join(' · ');
    final delta = student.deltaPts;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppDimensions.rdRankRow),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.rdTilePad,
          vertical: AppSpacing.tight,
        ),
        child: Row(
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: AppDimensions.rdListRank,
              ),
              child: Text(
                place == null ? '—' : l10n.rtbPodiumPlace('$place'),
                textAlign: TextAlign.center,
                style: AppTypography.titleSmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: place != null && place <= 3
                      ? AppColors.terreCuite
                      : AppColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            PersonAvatar(
              firstName: student.prenom ?? student.postnom ?? '',
              lastName: student.nom,
              personId: student.studentId,
              size: AppDimensions.rdStudentAvatar,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    student.fullName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.titleSmall.copyWith(
                      color: AppColors.bleuProfond,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (where.isNotEmpty)
                    Text(
                      where,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textMutedAa,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${ResultsFormat.whole(student.pourcentage)} %',
                  style: AppTypography.titleSmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: ResultsFormat.tone(student.pourcentage, seuil),
                  ),
                ),
                if (showDelta && delta != null) ResultsTrendPill(delta: delta),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
