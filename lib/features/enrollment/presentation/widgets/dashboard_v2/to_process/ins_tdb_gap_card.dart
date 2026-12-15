import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_points.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/to_process/ins_tdb_point_look.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

class InsTdbGapCard extends StatelessWidget {
  final DossierGap gap;
  final int count;
  final double share;
  final VoidCallback onTap;

  const InsTdbGapCard({
    super.key,
    required this.gap,
    required this.count,
    required this.share,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final look = insTdbGapLook(gap, l10n);
    // Le tuteur manquant est le même rouge que « sans tuteur » (R4).
    final urgency = gap == DossierGap.guardian
        ? InsTdbUrgency.red
        : InsTdbUrgency.ocre;
    final tone = insTdbTone(urgency);
    final shown = formatCount(count);
    return Semantics(
      button: true,
      label: '${look.label}, $shown. ${look.hint}',
      excludeSemantics: true,
      child: ResultsLift(
        radius: AppRadius.md.x,
        child: Material(
          color: AppColors.surfaceRaised,
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.brMd,
            side: BorderSide(color: AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Container(
                    width: AppDimensions.insTdbGapIcon,
                    height: AppDimensions.insTdbGapIcon,
                    decoration: BoxDecoration(
                      color: insTdbToneSoft(urgency),
                      borderRadius: AppRadius.brSm,
                    ),
                    child: Icon(
                      look.icon,
                      size: AppDimensions.insTdbPointGlyph - 2,
                      color: tone,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Expanded(
                              child: Text(
                                look.label,
                                style: AppTextStyles.bodyStrong.copyWith(
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            Text(
                              shown,
                              style: AppTextStyles.bodyStrong.copyWith(
                                fontSize: AppDimensions.insTdbGapCount,
                                color: DashboardTones.entete(tone),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          look.hint,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        ResultsGauge(
                          percent: share.clamp(0, 1) * 100,
                          color: insTdbBarTone(urgency),
                          track: insTdbToneSoft(urgency),
                          height: AppDimensions.insTdbGapBar,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  const Icon(
                    Icons.arrow_forward,
                    size: AppDimensions.insTdbPointGlyph - 4,
                    color: AppColors.bleuProfond,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Le filet pointillé qui sépare le pli de la carte.
class InsTdbDashedLine extends CustomPainter {
  final Color color;
  const InsTdbDashedLine(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = size.height;
    const dash = AppDimensions.insTdbFoldDash;
    for (var x = 0.0; x < size.width; x += dash * 2) {
      final y = size.height / 2;
      canvas.drawLine(Offset(x, y), Offset(x + dash, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant InsTdbDashedLine old) => old.color != color;
}
