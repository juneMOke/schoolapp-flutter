import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/closure/results_closure_class_card.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_closure.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/filling/results_fill_bits.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_segments.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La préparation d'une clôture (R16) : l'anneau des notes saisies et ses
/// comptes, puis les classes — à compléter, ou toutes.
class ResultsClosurePrep extends StatefulWidget {
  final ResultsClosureLine line;
  final ValueChanged<ResultsClassReadiness> onClass;

  const ResultsClosurePrep({
    super.key,
    required this.line,
    required this.onClass,
  });

  @override
  State<ResultsClosurePrep> createState() => _ResultsClosurePrepState();
}

class _ResultsClosurePrepState extends State<ResultsClosurePrep> {
  bool _all = false;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      if (constraints.maxWidth < AppBreakpoints.resultsFillRowMin * scale) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _summary(context),
            const SizedBox(height: AppDimensions.rdTabPad),
            _classes(context),
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: AppDimensions.rdClosePanel * scale,
            child: _summary(context),
          ),
          const SizedBox(width: AppDimensions.rdTabPad),
          Expanded(child: _classes(context)),
        ],
      );
    },
  );

  Widget _summary(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final line = widget.line;
    final percent = line.saisiePercent;
    // 99,6 % ne s'affiche jamais « 100 % ».
    final shown = percent == null
        ? null
        : percent >= 100
        ? 100
        : percent.round().clamp(0, 99);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.rdFigure,
        borderRadius: BorderRadius.circular(AppDimensions.rdFigureRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            ResultsFillRing(
              percent: shown,
              color: shown == 100 ? AppColors.rdReady : AppColors.rdAlmost,
              size: AppDimensions.rdCloseRing,
              stroke: AppDimensions.rdCloseRingStroke,
              style: AppTypography.rdStatFigure.copyWith(
                fontSize: AppTypography.headlineMedium.fontSize,
                color: AppColors.bleuProfond,
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ResultsLeadBold(
                    l10n.rtbPrepReady(line.classesPretes, line.classes),
                  ),
                  ResultsLeadBold(
                    l10n.rdCoursesToComplete(line.coursesToComplete),
                  ),
                  ResultsLeadBold(
                    l10n.rdIncompleteStudents(line.incompleteStudents),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _classes(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final late = widget.line.lateClasses;
    final all = widget.line.classesDetail;
    final shown = _all ? all : late;
    final title = Text(
      _all
          ? l10n.rtbPrepAllClasses
          : late.isEmpty
          ? l10n.rtbPrepAllReady
          : l10n.rdToCompleteTitle,
      style: AppTypography.titleSmall.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
    );
    final toggle = ResultsBoardSegments<bool>(
      value: _all,
      items: [(false, l10n.rdLateToggle), (true, l10n.rdAllToggle)],
      counts: {false: late.length, true: all.length},
      onChanged: (v) => setState(() => _all = v),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = AppSpacing.sm;
        final card =
            AppDimensions.rdCloseCard *
            MediaQuery.textScalerOf(context).scale(1);
        final fit = ((constraints.maxWidth + gap) / (card + gap)).floor().clamp(
          1,
          AppDimensions.rdCloseCardsPerRow,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (constraints.maxWidth >= AppBreakpoints.resultsRankRowMin)
              Row(
                children: [
                  Expanded(child: title),
                  toggle,
                ],
              )
            else ...[
              title,
              const SizedBox(height: gap),
              Align(alignment: AlignmentDirectional.centerStart, child: toggle),
            ],
            const SizedBox(height: AppDimensions.rdFriseGap),
            for (var i = 0; i < shown.length; i += fit) ...[
              if (i > 0) const SizedBox(height: gap),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var j = i; j < i + fit; j++) ...[
                      if (j > i) const SizedBox(width: gap),
                      Expanded(
                        child: j < shown.length
                            ? ResultsCascade(
                                key: ValueKey((_all, shown[j].classroomId)),
                                index: j,
                                child: ResultsClosureClassCard(
                                  item: shown[j],
                                  onTap: () => widget.onClass(shown[j]),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// « **12 / 18** classes prêtes » : le nombre de tête en gras.
class ResultsLeadBold extends StatelessWidget {
  final String text;

  const ResultsLeadBold(this.text, {super.key});

  static final _lead = RegExp(r'^\d[\d\s/]*');

  @override
  Widget build(BuildContext context) {
    final lead = _lead.firstMatch(text)?.group(0) ?? '';
    return Text.rich(
      TextSpan(
        style: AppTypography.resultsBannerText.copyWith(
          color: AppColors.textSecondary,
          height: 1.7,
        ),
        children: [
          TextSpan(
            text: lead,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          TextSpan(text: text.substring(lead.length)),
        ],
      ),
    );
  }
}
