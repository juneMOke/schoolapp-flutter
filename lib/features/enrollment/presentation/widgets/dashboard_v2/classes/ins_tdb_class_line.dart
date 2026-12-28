import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_row_arrow.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/components/charts/mirror_bar.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_classes_table.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/classes/ins_tdb_classes_cells.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/classes/ins_tdb_row_layout.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

class InsTdbClassLine extends StatelessWidget {
  final InsTdbRowLayout layout;
  final ClassRow row;
  final int scale;
  final VoidCallback onTap;

  const InsTdbClassLine({
    super.key,
    required this.layout,
    required this.row,
    required this.scale,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = row.counts;
    final motion = resultsMotion(context);
    // Survol (M4) : fond bleuté, la flèche glisse à côté du nom.
    return ResultsHover(
      builder: (context, hovered) => Semantics(
        button: true,
        label: l10n.insTdbClassA11y(row.name, formatCount(c.total)),
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          hoverColor: Colors.transparent,
          child: AnimatedContainer(
            duration: motion ? AppMotion.fast : Duration.zero,
            color: hovered
                ? AppColors.rowHoverWash
                : AppColors.rowHoverWashNone,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppDimensions.minTouchTarget,
              ),
              child: layout.row(
                barMirror: true,
                label: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: InsTdbRowLayout.classIndent,
                  ),
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          row.name,
                          style: AppTextStyles.body.copyWith(
                            fontSize: AppDimensions.insTdbCellNumber,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      if (!layout.compact) ...[
                        const SizedBox(width: AppSpacing.sm),
                        EteeloRowArrow(hovered: hovered),
                      ],
                    ],
                  ),
                ),
                mirror: MirrorBar(
                  left: c.girls,
                  right: c.boys,
                  scaleMax: scale,
                  leftColor: insTdbGirlsColor,
                  rightColor: insTdbBoysColor,
                  compact: layout.smallMirror,
                  semanticsLabel: l10n.insTdbMirrorA11y(
                    formatCount(c.girls),
                    formatCount(c.boys),
                  ),
                ),
                counts: [
                  for (final col in layout.shown)
                    InsTdbCountCell(
                      value: col.valueOf(c),
                      ink: col == InsTdbCountColumn.total
                          ? AppColors.bleuProfond
                          : col.ink(),
                      strong: col == InsTdbCountColumn.total,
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

class InsTdbChevron extends StatelessWidget {
  final bool open;
  final bool visible;

  const InsTdbChevron({super.key, required this.open, required this.visible});

  @override
  Widget build(BuildContext context) {
    if (!visible) {
      return const SizedBox(width: AppDimensions.insTdbChevronBox);
    }
    return Container(
      width: AppDimensions.insTdbChevronBox,
      height: AppDimensions.insTdbChevronBox,
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brSm,
        border: Border.all(color: AppColors.border),
      ),
      child: AnimatedRotation(
        turns: open ? 0.25 : 0,
        duration: resultsMotion(context)
            ? AppMotion.chevronTurn
            : Duration.zero,
        child: const Icon(
          Icons.chevron_right,
          size: AppDimensions.insTdbPointGlyph - 2,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
