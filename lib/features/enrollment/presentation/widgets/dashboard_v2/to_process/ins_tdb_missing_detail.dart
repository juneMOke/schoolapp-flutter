import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_overview.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_points.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/to_process/ins_tdb_point_look.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La part d'ocre du fond du pli.
const int _foldWashPercent = 6;

/// Le pli des dossiers à compléter (I3) : « › Ce qui manque, en détail »,
/// puis, ouvert, un motif par carte avec son nombre et sa barre.
class InsTdbMissingFold extends StatelessWidget {
  final bool open;
  final List<MissingCount> missing;
  final int incomplete;
  final ValueChanged<bool> onToggle;
  final ValueChanged<DossierGap> onGap;

  const InsTdbMissingFold({
    super.key,
    required this.open,
    required this.missing,
    required this.incomplete,
    required this.onToggle,
    required this.onGap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tone = insTdbTone(InsTdbUrgency.ocre);
    final ink = AppColors.warningInk;
    final gaps = missing.where((m) => m.count > 0).toList();
    return DecoratedBox(
      decoration: BoxDecoration(
        color: DashboardTones.teinte(tone, _foldWashPercent),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomPaint(
            painter: _DashedLine(
              tone.withValues(alpha: AppDimensions.insTdbFoldBorderAlpha),
            ),
            size: const Size.fromHeight(AppDimensions.rtbDivider),
          ),
          Semantics(
            button: true,
            expanded: open,
            child: InkWell(
              onTap: () => onToggle(!open),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppDimensions.minTouchTarget,
                ),
                child: Padding(
                  // Le chevron s'aligne sur la phrase de la carte.
                  padding: const EdgeInsetsDirectional.only(
                    start:
                        AppSpacing.md * 2 +
                        AppDimensions.insTdbPointAccent +
                        AppDimensions.insTdbPointIcon,
                    end: AppSpacing.md,
                  ),
                  child: Row(
                    children: [
                      AnimatedRotation(
                        turns: open ? 0.25 : 0,
                        duration: AppMotion.fast,
                        child: Icon(
                          Icons.chevron_right,
                          size: AppDimensions.insTdbPointGlyph,
                          color: ink,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Flexible(
                        child: Text(
                          open
                              ? l10n.insTdbMissingHide
                              : l10n.insTdbMissingShow,
                          style: AppTextStyles.bodyStrong.copyWith(
                            fontSize: AppDimensions.insTdbPointText,
                            color: ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (open)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _GapGrid(gaps: gaps, incomplete: incomplete, onGap: onGap),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.insTdbMissingNote,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _GapGrid extends StatelessWidget {
  final List<MissingCount> gaps;
  final int incomplete;
  final ValueChanged<DossierGap> onGap;

  const _GapGrid({
    required this.gaps,
    required this.incomplete,
    required this.onGap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns =
            ((constraints.maxWidth + AppSpacing.md) /
                    (AppDimensions.insTdbGapMinWidth + AppSpacing.md))
                .floor()
                .clamp(1, gaps.isEmpty ? 1 : gaps.length);
        // Ligne par ligne, cartes d'une ligne à même hauteur.
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var start = 0; start < gaps.length; start += columns) ...[
              if (start > 0) const SizedBox(height: AppSpacing.md),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = start; i < start + columns; i++) ...[
                      if (i > start) const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: i < gaps.length
                            ? _GapCard(
                                gap: gaps[i].gap,
                                count: gaps[i].count,
                                share: incomplete == 0
                                    ? 0
                                    : gaps[i].count / incomplete,
                                onTap: () => onGap(gaps[i].gap),
                              )
                            : const SizedBox(),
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

class _GapCard extends StatelessWidget {
  final DossierGap gap;
  final int count;
  final double share;
  final VoidCallback onTap;

  const _GapCard({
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
                      ClipRRect(
                        borderRadius: AppRadius.brPill,
                        child: LinearProgressIndicator(
                          value: share.clamp(0, 1),
                          minHeight: AppDimensions.insTdbGapBar,
                          color: tone,
                          backgroundColor: insTdbToneSoft(urgency),
                        ),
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
    );
  }
}

/// Le filet pointillé qui sépare le pli de la carte.
class _DashedLine extends CustomPainter {
  final Color color;
  const _DashedLine(this.color);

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
  bool shouldRepaint(covariant _DashedLine old) => old.color != color;
}
