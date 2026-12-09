import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_adaptive_dialog.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_dialog_dark_header.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/repositories/results_dashboard_repository.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_students_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/common/results_student_row.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/states/results_dashboard_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La liste des élèves derrière un chiffre (une tranche, « sous le seuil »,
/// « en baisse ») — sur la même question que la page, page par page.
class ResultsStudentsDialog extends StatelessWidget {
  final String eyebrow;
  final String title;
  final bool showDelta;

  const ResultsStudentsDialog({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.showDelta,
  });

  static Future<void> show(
    BuildContext context, {
    required String academicYearId,
    required ResultsQuestion question,
    required ResultsStudentFilter filter,
    required String eyebrow,
    required String title,
  }) => showEteeloAdaptiveDialog<void>(
    context: context,
    builder: (_) => BlocProvider(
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
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EteeloAdaptiveDialog(
      maxWidth: AppDimensions.rtbModalMaxWidth,
      maxHeight: AppDimensions.rtbModalMaxWidth * 1.4,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EteeloDialogDarkHeader(
            eyebrow: eyebrow,
            title: title,
            titleMaxLines: 2,
            onClose: () => Navigator.of(context).pop(),
          ),
          Flexible(
            child: BlocBuilder<ResultsStudentsCubit, ResultsStudentsState>(
              builder: (context, state) => switch (state.status) {
                ResultsStudentsStatus.loading => const Padding(
                  padding: EdgeInsets.all(AppDimensions.spacingM),
                  child: EteeloListSkeleton(rowCount: 6),
                ),
                ResultsStudentsStatus.failure => SingleChildScrollView(
                  padding: const EdgeInsets.all(AppDimensions.spacingM),
                  child: ResultsDashboardErrorState(
                    failure: state.failure!,
                    onRetry: () => context.read<ResultsStudentsCubit>().load(),
                  ),
                ),
                _ when state.eleves.isEmpty => SingleChildScrollView(
                  padding: const EdgeInsets.all(AppDimensions.spacingM),
                  child: EteeloEmptyResult(
                    medallionIcon: Icons.people_outline,
                    label: l10n.rtbStudentsEmptyTitle,
                    description: l10n.rtbStudentsEmptyMessage,
                  ),
                ),
                _ => _List(state: state, showDelta: showDelta),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _List extends StatelessWidget {
  final ResultsStudentsState state;
  final bool showDelta;

  const _List({required this.state, required this.showDelta});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final count = state.eleves.length + (state.hasMore ? 1 : 0) + 1;
    return ListView.builder(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.spacingM,
        AppDimensions.spacingS,
        AppDimensions.spacingM,
        AppDimensions.spacingM,
      ),
      itemCount: count,
      itemBuilder: (context, i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppDimensions.spacingS),
            child: Text(
              state.comparaisonLibelle == null
                  ? l10n.rtbStudentsCount(state.total)
                  : l10n.rtbStudentsCountVersus(
                      state.total,
                      state.comparaisonLibelle!,
                    ),
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          );
        }
        final index = i - 1;
        if (index < state.eleves.length) {
          return ResultsStudentRow(
            student: state.eleves[index],
            showDelta: showDelta,
          );
        }
        return Padding(
          padding: const EdgeInsets.only(top: AppDimensions.spacingS),
          child: Center(
            child: OutlinedButton(
              onPressed: state.loadingMore
                  ? null
                  : () => context.read<ResultsStudentsCubit>().more(),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, AppDimensions.minTouchTarget),
              ),
              child: Text(
                state.loadingMore
                    ? l10n.rtbStudentsLoading
                    : l10n.rtbStudentsMore,
              ),
            ),
          ),
        );
      },
    );
  }
}
