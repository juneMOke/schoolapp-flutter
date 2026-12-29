import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_row_arrow.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_disclosure.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/charts/mirror_bar.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_classes_table.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/classes/ins_tdb_classes_cells.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/classes/ins_tdb_row_layout.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/classes/ins_tdb_class_line.dart';

/// La part de la teinte du cycle dans le dégradé de sa ligne, et dans le
/// fond de ses classes.
const int _cycleWashPercent = 12;
const int _classWashPercent = 3;
const int _borderPercent = 35;

/// Un cycle (ou les non-affectés) : liseré et dégradé de sa couleur,
/// chevron, « {n} classes · {p} % », puis, déplié, ses classes (R6, I4).
class InsTdbCycleBlock extends StatelessWidget {
  final InsTdbRowLayout layout;
  final Color tone;
  final String label;
  final String meta;
  final RowCounts totals;
  final List<ClassRow> classes;
  final bool open;
  final int cycleScale;
  final int classScale;

  /// Nul : la ligne ne se déplie pas (non-affectés).
  final VoidCallback? onToggle;
  final ValueChanged<ClassRow> onClass;

  const InsTdbCycleBlock({
    super.key,
    required this.layout,
    required this.tone,
    required this.label,
    required this.meta,
    required this.totals,
    required this.classes,
    required this.open,
    required this.cycleScale,
    required this.classScale,
    required this.onToggle,
    required this.onClass,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget name() {
      final text = Text(
        label,
        style: AppTextStyles.bodyStrong.copyWith(
          fontSize: layout.compact
              ? AppDimensions.insTdbCellNumber
              : AppDimensions.insTdbCycleLabel,
          color: AppColors.bleuProfond,
        ),
      );
      // Au téléphone en grand texte, un mot seul (« Maternelle ») rétrécit
      // au lieu de se couper ; « Non affectés » passe à la ligne.
      return layout.compact && !label.contains(' ')
          ? FittedBox(fit: BoxFit.scaleDown, child: text)
          : text;
    }

    // Survol (M4) : la flèche glisse à côté du nom du cycle.
    Widget head(bool hovered) => Container(
      constraints: const BoxConstraints(
        minHeight: AppDimensions.insTdbCycleRowMin,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            DashboardTones.teinte(tone, _cycleWashPercent),
            AppColors.surfaceRaised,
          ],
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: layout.row(
        barMirror: true,
        label: Row(
          children: [
            InsTdbChevron(open: open, visible: onToggle != null),
            SizedBox(width: layout.compact ? AppSpacing.sm : AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  name(),
                  Text(
                    meta,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            // La flèche du survol garde sa place : au téléphone, elle la
            // prendrait au nom du cycle, coupé en plein mot.
            if (onToggle != null && !layout.compact) ...[
              const SizedBox(width: AppSpacing.sm),
              EteeloRowArrow(hovered: hovered),
            ],
          ],
        ),
        mirror: _mirror(totals, cycleScale, l10n),
        counts: [
          for (final c in layout.shown)
            InsTdbCountCell(
              value: c.valueOf(totals),
              ink: c == InsTdbCountColumn.total
                  ? AppColors.bleuProfond
                  : c.ink(),
              strong: true,
              size: c == InsTdbCountColumn.total
                  ? AppDimensions.insTdbCycleTotal
                  : AppDimensions.insTdbCellNumber,
            ),
        ],
      ),
    );
    return Material(
      color: DashboardTones.teinte(tone, _classWashPercent),
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.brMd,
        side: BorderSide(color: DashboardTones.teinte(tone, _borderPercent)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                button: onToggle != null,
                expanded: onToggle == null ? null : open,
                label: l10n.insTdbCycleA11y(
                  label,
                  meta,
                  formatCount(totals.total),
                ),
                excludeSemantics: true,
                child: ResultsHover(
                  builder: (context, hovered) =>
                      InkWell(onTap: onToggle, child: head(hovered)),
                ),
              ),
              // Les classes descendent sous leur cycle, en cascade (M3).
              EteeloDisclosure(
                open: open,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, c) in classes.indexed) ...[
                      const Divider(height: AppDimensions.rtbDivider),
                      ResultsCascade.drop(
                        index: i,
                        child: InsTdbClassLine(
                          layout: layout,
                          row: c,
                          scale: classScale,
                          onTap: () => onClass(c),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          PositionedDirectional(
            start: 0,
            top: 0,
            bottom: 0,
            width: AppDimensions.insTdbPointAccent,
            child: ColoredBox(color: tone),
          ),
        ],
      ),
    );
  }

  Widget _mirror(RowCounts c, int scale, AppLocalizations l10n) => MirrorBar(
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
  );
}
