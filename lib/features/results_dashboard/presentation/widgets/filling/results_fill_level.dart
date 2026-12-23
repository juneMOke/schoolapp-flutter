import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_disclosure.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_filling.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_fill_look.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/filling/results_fill_bits.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/filling/results_fill_row.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un niveau (R6) : son anneau, ses classes en cases colorées, et ses lignes
/// quand il est déplié (M4).
class ResultsFillLevel extends StatelessWidget {
  final ResultsLevelFill level;
  final bool open;
  final VoidCallback onToggle;
  final ValueChanged<ResultsClassFill> onOpenClass;

  const ResultsFillLevel({
    super.key,
    required this.level,
    required this.open,
    required this.onToggle,
    required this.onOpenClass,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final motion = resultsMotion(context);
    final counts = level.counts;
    final worst = ResultsFillLook.of(
      l10n,
      ResultsFillLook.worst(level.lines.map((c) => c.state)),
    );
    final ready = l10n.rdLevelReady(level.ready, level.classes);
    return ResultsBoardCard(
      padding: EdgeInsets.zero,
      border: open ? AppColors.rdOpenBorder : null,
      child: ClipRRect(
        borderRadius: ResultsBoardCard.innerRadius,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              button: true,
              expanded: open,
              child: Material(
                color: open ? AppColors.rdHeadOpen : AppColors.surfaceRaised,
                child: InkWell(
                  onTap: onToggle,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final wide =
                          constraints.maxWidth >=
                          AppBreakpoints.resultsFillRowMin;
                      final head = Row(
                        children: [
                          ResultsFillRing(
                            percent: counts.percent,
                            color: worst.color,
                            size: wide
                                ? AppDimensions.rdRingLevel
                                : AppDimensions.rdRingLevelCompact,
                            stroke: AppDimensions.rdRingLevelStroke,
                            style: AppTypography.labelMedium.copyWith(
                              color: AppColors.bleuProfond,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(width: wide ? AppSpacing.lg : AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  level.label,
                                  style: AppTypography.rdTab.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.bleuProfond,
                                  ),
                                ),
                                Text(
                                  counts.missing == 0
                                      ? ready
                                      : l10n.rdLevelLine(
                                          ready,
                                          l10n.rdMissing(counts.missing),
                                        ),
                                  style: AppTypography.resultsBannerText
                                      .copyWith(color: AppColors.textMutedAa),
                                ),
                              ],
                            ),
                          ),
                          if (wide) ...[
                            for (final state in const [
                              ResultsFillState.ready,
                              ResultsFillState.almost,
                              ResultsFillState.late,
                            ])
                              if (level.countOf(state) > 0) ...[
                                const SizedBox(width: AppSpacing.tight),
                                _CountPill(
                                  look: ResultsFillLook.of(l10n, state),
                                  count: level.countOf(state),
                                ),
                              ],
                            const SizedBox(width: AppSpacing.lg),
                            SizedBox(
                              width: AppDimensions.rdLevelCells,
                              child: _ClassCells(level: level),
                            ),
                          ],
                          SizedBox(width: wide ? AppDimensions.rdTilePad : 0),
                          AnimatedRotation(
                            turns: open ? 0.5 : 0,
                            duration: motion
                                ? AppMotion.chevronTurn
                                : Duration.zero,
                            child: const Icon(
                              Icons.expand_more_rounded,
                              size: AppSpacing.xl,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      );
                      return ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: AppDimensions.rdLevelHead,
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: wide
                                ? AppDimensions.rdTabPad
                                : AppDimensions.rdTilePad,
                            vertical: AppSpacing.md,
                          ),
                          child: wide
                              ? head
                              : Column(
                                  children: [
                                    head,
                                    const SizedBox(height: AppSpacing.sm),
                                    _ClassCells(level: level),
                                  ],
                                ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            EteeloDisclosure(
              open: open,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, c) in level.lines.indexed) ...[
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.rdRowLine,
                    ),
                    ResultsCascade.drop(
                      index: i,
                      child: ResultsFillRow(
                        key: ValueKey(c.classroomId),
                        classe: c,
                        onOpen: () => onOpenClass(c),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CountPill extends StatelessWidget {
  final ResultsFillLook look;
  final int count;

  const _CountPill({required this.look, required this.count});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: look.soft, borderRadius: AppRadius.brPill),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs / 2 + 1,
      ),
      child: ResultsFillDot(
        color: look.color,
        text: '$count',
        style: AppTypography.labelMedium.copyWith(
          color: look.ink,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}

/// Une case par classe, dans l'ordre des noms, remplie à hauteur de la saisie.
class _ClassCells extends StatelessWidget {
  final ResultsLevelFill level;

  const _ClassCells({required this.level});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final classes = [...level.lines]..sort((a, b) => a.name.compareTo(b.name));
    if (classes.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = AppSpacing.xs;
        // Beaucoup de classes : elles passent à la ligne plutôt que de se
        // réduire à un trait.
        final perLine =
            ((constraints.maxWidth + gap) /
                    (AppDimensions.rdLevelCellMin + gap))
                .floor()
                .clamp(1, classes.length);
        final width = (constraints.maxWidth - gap * (perLine - 1)) / perLine;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final c in classes)
              SizedBox(
                width: width.floorToDouble(),
                child: _cell(ResultsFillLook.of(l10n, c.state), c),
              ),
          ],
        );
      },
    );
  }

  Widget _cell(ResultsFillLook look, ResultsClassFill c) => ClipRRect(
    borderRadius: BorderRadius.circular(AppDimensions.rdLevelCellRadius),
    child: ColoredBox(
      color: look.soft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppDimensions.rdLevelCell),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: ((c.counts.percent ?? 100) / 100).clamp(0.0, 1.0),
                child: ColoredBox(color: look.cell),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              child: Text(
                ResultsFillLook.letter(c.name),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelSmall.copyWith(
                  color: look.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
