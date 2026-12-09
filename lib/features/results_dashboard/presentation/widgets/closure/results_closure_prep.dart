import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_closure.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/common/results_bits.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/common/results_segmented.dart';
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
                painter: _RingPainter(
                  fraction: v / 100,
                  color: ready ? AppColors.vertSavane : AppColors.warning,
                ),
                child: Center(
                  child: Text(
                    '${v.round()}%',
                    style: AppTextStyles.bodyStrong.copyWith(
                      color: AppColors.bleuProfond,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppDimensions.spacingM),
          Expanded(
            child: DefaultTextStyle.merge(
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.rtbPrepReady(line.classesPretes, line.classes)),
                  Text(l10n.rtbPrepCourses(line.coursSansNote)),
                  Text(l10n.rtbPrepStudents(line.elevesSansNote)),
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
        Wrap(
          spacing: AppDimensions.spacingS,
          runSpacing: AppDimensions.spacingS,
          crossAxisAlignment: WrapCrossAlignment.center,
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
        Wrap(
          spacing: AppDimensions.spacingS,
          runSpacing: AppDimensions.spacingS,
          children: [for (final c in shown) _ClassCard(c)],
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
            SizedBox(
              width: AppDimensions.rtbPickerMinWidth + AppDimensions.rtbRing,
              child: ring,
            ),
            const SizedBox(width: AppDimensions.spacingM),
            Expanded(child: list),
          ],
        );
      },
    );
  }
}

class _ClassCard extends StatelessWidget {
  final ResultsClassReadiness item;

  const _ClassCard(this.item);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ready = item.prete || item.scellee;
    return Container(
      width: AppDimensions.rtbLateCardWidth,
      padding: const EdgeInsets.all(
        AppDimensions.spacingS + AppDimensions.spacingXS / 2,
      ),
      decoration: BoxDecoration(
        color: ready ? AppColors.rtbReadySurface : AppColors.rtbLateSurface,
        borderRadius: BorderRadius.circular(AppDimensions.rtbCellRadius),
        border: Border.all(
          color: ready ? AppColors.rtbReadyBorder : AppColors.rtbLateBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.classe,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyStrong,
                ),
              ),
              Text(
                ready
                    ? l10n.rtbPrepClassReady
                    : '${ResultsFormat.whole(item.saisiePercent)} %',
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w600,
                  color: ready ? AppColors.rtbUpInk : AppColors.rtbGoldInk,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingXS),
          ResultsGauge(
            percent: ready ? 100 : item.saisiePercent,
            color: ready ? AppColors.vertSavane : AppColors.warning,
          ),
          if (!ready) ...[
            const SizedBox(height: AppDimensions.spacingXS),
            Text(
              l10n.rtbPrepCourses(item.coursSansNote),
              style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
            ),
          ],
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double fraction;
  final Color color;

  _RingPainter({required this.fraction, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = AppDimensions.rtbRingStroke;
    final rect = Offset.zero & size;
    final arc = rect.deflate(stroke / 2);
    final track = Paint()
      ..color = AppColors.rtbTrack
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawArc(arc, 0, 2 * math.pi, false, track);
    if (fraction <= 0) return;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      arc,
      -math.pi / 2,
      2 * math.pi * fraction.clamp(0.0, 1.0),
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.fraction != fraction || old.color != color;
}
