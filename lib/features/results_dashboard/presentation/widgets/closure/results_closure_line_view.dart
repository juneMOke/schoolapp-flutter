import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/closure/results_missing_exams_panel.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_closure.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/school_closing_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/closure/results_closure_prep.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/closure/results_closure_progress.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/closure/results_closure_track.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_button.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un rythme de l'école : sa frise, sa préparation, puis « Rouvrir » et
/// « Clôturer ».
class ResultsClosureLineView extends StatelessWidget {
  final ResultsClosureLine line;
  final List<ResultsFriseCase> cases;
  final SchoolClosingState closing;

  /// Le libellé du rythme, en rythme mixte (« Primaire »).
  final String? caption;
  final VoidCallback? onClose;
  final VoidCallback? onReopen;
  final ValueChanged<ResultsClassReadiness> onClass;

  /// Déclare un cours « sans examen » ; `null` sans le droit de clôturer.
  final void Function(ResultsMissingExams classe, ResultsMissingExam exam)?
  onWithoutExam;

  /// Annule cette déclaration ; `null` sans le droit de clôturer.
  final void Function(ResultsMissingExams classe, ResultsMissingExam exam)?
  onRestoreExam;

  const ResultsClosureLineView({
    super.key,
    required this.line,
    required this.cases,
    required this.closing,
    required this.onClass,
    this.caption,
    this.onClose,
    this.onReopen,
    this.onWithoutExam,
    this.onRestoreExam,
  });

  String _message(AppLocalizations l10n) {
    if (line.allClosed) return l10n.rtbClosureNothing;
    final refusal = line.refusCloture;
    if (refusal != null) return refusal.message ?? l10n.rtbClosureRefused;
    final code = line.code ?? '';
    if (line.examensManquants.isNotEmpty) return _exceptRefused(l10n, code);
    if (line.elevesSansNote > 0) {
      return l10n.rdCloseNowUnranked(line.elevesSansNote, code);
    }
    return line.lateClasses.isEmpty
        ? l10n.rtbClosureAllReady
        : l10n.rdCloseNowZero(code);
  }

  /// Des classes seraient refusées faute d'examen : la clôture ne prend que
  /// les autres, et la conséquence annoncée ne parle que d'elles.
  String _exceptRefused(AppLocalizations l10n, String code) {
    final others = line.closableClasses;
    if (others.isEmpty && line.classesDetail.isNotEmpty) {
      return l10n.rdCloseNowBlocked(code);
    }
    final unranked = others.fold(0, (n, c) => n + c.elevesSansNote);
    return [
      l10n.rdCloseNowExcept(line.examensManquants.length),
      if (unranked > 0)
        l10n.rdOthersUnranked(unranked, code)
      else if (others.any((c) => !c.prete))
        l10n.rdOthersZero(code),
    ].join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final mine = closing.cibleKey != null && closing.cibleKey == line.cibleKey;
    final running = mine && closing.busy;
    // Une clôture sans refus se lit dans le bandeau « P5 est clôturée ».
    final clean =
        closing.status == SchoolClosingStatus.done &&
        (closing.task?.refusees ?? 0) == 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (caption != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Text(
              caption!,
              style: AppTypography.titleSmall.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        if (cases.isNotEmpty) ...[
          ResultsClosureTrack(cases: cases, currentKey: line.cibleKey),
          const SizedBox(height: AppDimensions.rdPanelPad),
        ],
        // Pas commencée : le refus, en bas, le dit seul.
        if (!line.allClosed && !line.notStarted) ...[
          ResultsClosurePrep(line: line, onClass: onClass),
          const SizedBox(height: AppDimensions.rdTabPad),
        ],
        if (line.examensManquants.isNotEmpty) ...[
          ResultsMissingExamsPanel(
            classes: line.examensManquants,
            onDeclare: running ? null : onWithoutExam,
          ),
          const SizedBox(height: AppDimensions.rdTabPad),
        ],
        if (line.examensDispenses.isNotEmpty) ...[
          ResultsMissingExamsPanel(
            declared: true,
            classes: line.examensDispenses,
            onDeclare: running ? null : onRestoreExam,
          ),
          const SizedBox(height: AppDimensions.rdTabPad),
        ],
        if (mine && closing.status != SchoolClosingStatus.idle && !clean) ...[
          ResultsClosureProgress(state: closing),
          const SizedBox(height: AppDimensions.rdTabPad),
        ],
        const Divider(height: 1, thickness: 1, color: AppColors.border),
        const SizedBox(height: AppSpacing.lg),
        _footer(context, l10n, running),
      ],
    );
  }

  Widget _footer(BuildContext context, AppLocalizations l10n, bool running) {
    final reopenable = line.rouvrable;
    final blocked =
        reopenable != null && onReopen != null && !reopenable.possible;
    final text = AppTypography.resultsBannerText.copyWith(
      color: AppColors.textSecondary,
    );
    final message = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(_message(l10n), style: text),
        // Un bouton éteint dit pourquoi, même au doigt.
        if (blocked)
          Text(
            reopenable.refus?.message ??
                l10n.rtbReopenImpossible(ResultsUnitScope.of(context)),
            style: text.copyWith(color: AppColors.textMutedAa),
          ),
      ],
    );
    final actions = [
      if (reopenable != null && onReopen != null)
        TextButton.icon(
          onPressed: reopenable.possible && !running ? onReopen : null,
          icon: const Icon(Icons.replay_rounded, size: AppDimensions.rdTabIcon),
          label: Text(l10n.rtbReopenCode(reopenable.code)),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.bleuArdoise,
            textStyle: AppTypography.labelLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            minimumSize: Size(
              0,
              pointerTarget(context, AppDimensions.minTouchTarget),
            ),
          ),
        ),
      if (!line.allClosed && onClose != null)
        ResultsBoardButton(
          primary: true,
          icon: Icons.lock_outline_rounded,
          label: running ? l10n.rdClosing : l10n.rtbCloseCode(line.code ?? ''),
          onPressed: line.peutCloturer && !running ? onClose : null,
        ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <
            AppBreakpoints.resultsFiltersRowMin *
                MediaQuery.textScalerOf(context).scale(1)) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              message,
              if (actions.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppDimensions.rdFriseGap,
                  runSpacing: AppSpacing.sm,
                  children: actions,
                ),
              ],
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: message),
            for (final a in actions) ...[
              const SizedBox(width: AppDimensions.rdFriseGap),
              a,
            ],
          ],
        );
      },
    );
  }
}
