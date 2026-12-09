import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_ring.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_closure.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/components/results/results_segmented.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/closure/results_closure_cards.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La préparation d'une clôture : l'anneau des notes saisies, les comptes
/// (classes prêtes, cours et élèves sans note), puis les classes — en retard
/// seulement, ou toutes.
class ResultsClosurePrep extends StatefulWidget {
  final ResultsClosureLine line;

  const ResultsClosurePrep({super.key, required this.line});

  @override
  State<ResultsClosurePrep> createState() => _ResultsClosurePrepState();
}

class _ResultsClosurePrepState extends State<ResultsClosurePrep> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final line = widget.line;
    final late = line.lateClasses;
    final shown = _all ? line.classesDetail : late;
    final percent = line.saisiePercent ?? 0;
    final ready = percent >= 100;
    final ring = Container(
      padding: const EdgeInsets.all(AppDimensions.spacingM),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(AppDimensions.rtbGroupRadius),
      ),
      child: Row(
        children: [
          SizedBox(
            width: AppDimensions.rtbRing,
            height: AppDimensions.rtbRing,
            child: TweenAnimationBuilder<double>(
              tween: Tween(
                begin: resultsMotion(context) ? 0 : percent,
                end: percent,
              ),
              duration: resultsMotion(context)
                  ? AppMotion.entranceSlow
                  : Duration.zero,
              curve: AppMotion.outCurve,
              builder: (context, v, _) => CustomPaint(
                painter: ResultsRingPainter(
                  fraction: v / 100,
                  color: ready ? AppColors.vertSavane : AppColors.warning,
                ),
                child: Center(
                  child: Text(
                    '${v.round()}%',
                    style: AppTextStyles.sectionTitle.copyWith(
                      fontSize: AppDimensions.rtbRingLabel,
                      color: AppColors.bleuProfond,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppDimensions.spacingM),
          Expanded(
            child: DefaultTextStyle.merge(
              style: AppTextStyles.body.copyWith(
                color: AppColors.textSecondary,
                height: AppDimensions.rtbPrepLineHeight,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ResultsLeadBold(
                    l10n.rtbPrepReady(line.classesPretes, line.classes),
                  ),
                  ResultsLeadBold(l10n.rtbPrepCourses(line.coursSansNote)),
                  ResultsLeadBold(l10n.rtbPrepStudents(line.elevesSansNote)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
    final list = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Le titre à gauche, la bascule à droite (maquette) ; elle passe
        // dessous quand la place manque.
        Wrap(
          spacing: AppDimensions.spacingS,
          runSpacing: AppDimensions.spacingS,
          crossAxisAlignment: WrapCrossAlignment.center,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text(
              _all
                  ? l10n.rtbPrepAllClasses
                  : late.isEmpty
                  ? l10n.rtbPrepAllReady
                  : l10n.rtbPrepLateClasses,
              style: AppTextStyles.bodyStrong,
            ),
            ResultsSegmented<bool>(
              value: _all,
              options: [
                (false, l10n.rtbPrepLateToggle(late.length)),
                (true, l10n.rtbPrepAllToggle(line.classesDetail.length)),
              ],
              onChanged: (v) => setState(() => _all = v),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spacingS),
        // Les cartes occupent toute la largeur, trois par ligne au plus.
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = AppDimensions.spacingS;
            final fit =
                ((constraints.maxWidth + gap) /
                        (AppDimensions.rtbLateCardWidth + gap))
                    .floor()
                    .clamp(1, AppDimensions.rtbLateCardsPerRow);
            final width = (constraints.maxWidth - gap * (fit - 1)) / fit;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final c in shown)
                  SizedBox(width: width, child: ResultsClassCard(c)),
              ],
            );
          },
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < AppBreakpoints.detailCompactMax) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ring,
              const SizedBox(height: AppDimensions.spacingM),
              list,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: AppDimensions.rtbPrepPanelWidth, child: ring),
            const SizedBox(width: AppDimensions.spacingM),
            Expanded(child: list),
          ],
        );
      },
    );
  }
}
