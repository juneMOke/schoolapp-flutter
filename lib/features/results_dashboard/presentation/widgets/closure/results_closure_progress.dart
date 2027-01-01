import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_closure.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/school_closing_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La clôture qui tourne sur le serveur — « 7 / 18 classes » et une barre —
/// puis son issue : réussie, ou les classes refusées avec leur raison.
/// Quitter la page n'arrête rien.
class ResultsClosureProgress extends StatelessWidget {
  final SchoolClosingState state;

  const ResultsClosureProgress({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final task = state.task;
    final total = task?.classes ?? 0;
    final done = task?.faites ?? 0;
    final code = state.code ?? '';
    final (String line, Color ink, Color soft) = switch (state.status) {
      SchoolClosingStatus.starting => (
        l10n.rtbClosingStarting(code),
        AppColors.bleuArdoise,
        AppColors.surfaceAlt,
      ),
      SchoolClosingStatus.running => (
        l10n.rtbClosingRunning(code, done, total),
        AppColors.bleuArdoise,
        AppColors.surfaceAlt,
      ),
      SchoolClosingStatus.done when (task?.refusees ?? 0) > 0 => (
        l10n.rtbClosingPartial(code, task!.refusees),
        AppColors.rtbGoldInk,
        AppColors.rtbCurrentSoft,
      ),
      SchoolClosingStatus.done => (
        l10n.rtbClosingDone(code),
        AppColors.rtbUpInk,
        AppColors.rtbClosedSoft,
      ),
      _ => (
        _failure(l10n, state, ResultsUnitScope.of(context)),
        AppColors.rtbDownInk,
        AppColors.rtbDownSoft,
      ),
    };
    final refused = task?.refused ?? const <ResultsClassResult>[];
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(
          AppDimensions.spacingM - AppDimensions.spacingXS,
        ),
        decoration: BoxDecoration(
          color: soft,
          borderRadius: BorderRadius.circular(AppDimensions.rtbCellRadius),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(line, style: AppTextStyles.bodyStrong.copyWith(color: ink)),
            if (state.busy) ...[
              const SizedBox(height: AppDimensions.spacingS),
              ClipRRect(
                borderRadius: BorderRadius.circular(
                  AppDimensions.rtbChipRadius,
                ),
                child: LinearProgressIndicator(
                  value: total > 0 ? (done / total).clamp(0.0, 1.0) : null,
                  minHeight: AppDimensions.bulletinsProgressBar,
                  color: ink,
                  backgroundColor: AppColors.surfaceRaised,
                ),
              ),
              if (state.suiviPerdu) ...[
                const SizedBox(height: AppDimensions.spacingXS),
                Text(
                  l10n.rtbClosingLost,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
            for (final r in refused)
              Padding(
                padding: const EdgeInsets.only(top: AppDimensions.spacingXS),
                child: Text(
                  l10n.rtbClosingRefusedClass(
                    r.classe,
                    r.erreur?.message ?? r.erreur?.code ?? '—',
                  ),
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static String _failure(
    AppLocalizations l10n,
    SchoolClosingState state,
    String unit,
  ) => switch (state.failure) {
    SchoolClosingFailure.previewStale => l10n.rtbClosingStale(
      state.elevesSansNote ?? 0,
    ),
    SchoolClosingFailure.previousOpen => l10n.rtbClosingPreviousOpen(unit),
    SchoolClosingFailure.notStarted => l10n.rtbClosingNotStarted(unit),
    SchoolClosingFailure.alreadyClosed => l10n.rtbClosingAlreadyClosed(unit),
    SchoolClosingFailure.forbidden => l10n.rtbClosingForbidden(unit),
    SchoolClosingFailure.uncertain => l10n.rtbClosingUncertain,
    SchoolClosingFailure.taskFailed => l10n.rtbClosingTaskFailed,
    _ => state.serverMessage ?? l10n.rtbClosingRefused,
  };
}
