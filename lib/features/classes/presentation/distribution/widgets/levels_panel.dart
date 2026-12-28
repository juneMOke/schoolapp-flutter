import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/board/classes_board_cubit.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_section_head.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/board/level_distribution_filter.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/level_card.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/level_filter_bar.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les niveaux, dans l'ordre des cycles, filtrés.
class LevelsPanel extends StatelessWidget {
  final ClassesBoard board;
  final LevelCounts counts;
  final LevelFilter filter;
  final ValueChanged<LevelFilter> onFilter;
  final ValueChanged<String> onOpen;

  /// Faux pour un enseignant : ses classes, sans filtre ni état.
  final bool complete;

  const LevelsPanel({
    super.key,
    required this.board,
    required this.counts,
    required this.filter,
    required this.onFilter,
    required this.onOpen,
    this.complete = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final families = {
      for (final cycle in board.cycles)
        for (final level in cycle.levels) level.id: cycle.family,
    };
    final shown = counts.matching(complete ? filter : LevelFilter.all);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: const BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brCard,
        border: Border.fromBorderSide(BorderSide(color: AppColors.border)),
        boxShadow: AppElevation.shadowCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EteeloSectionHead(
            icon: Icons.grid_view_rounded,
            title: l10n.clsRepLevels,
            subtitle: complete
                ? l10n.clsRepLevelsHint
                : context
                          .read<ClassesBoardCubit>()
                          .state
                          .scope
                          ?.ownClassesOnly ??
                      false
                ? l10n.clsRepLevelsOwnHint
                : l10n.clsRepLevelsReadHint,
          ),
          const SizedBox(height: AppSpacing.md),
          const _FadingLine(),
          const SizedBox(height: AppSpacing.gridGap),
          if (complete) ...[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: LevelFilterBar(
                counts: counts,
                filter: filter,
                onFilter: onFilter,
              ),
            ),
            const SizedBox(height: AppSpacing.gridGap),
          ],
          if (shown.isEmpty)
            EteeloEmptyResult(
              label: filter == LevelFilter.toTreat
                  ? l10n.clsRepFilterEmptyToTreat
                  : l10n.clsRepFilterEmpty,
              medallionIcon: Icons.check_rounded,
              accentColor: AppColors.gestureOk,
              fullWidthCard: true,
              primaryAction: KubaButton(
                label: l10n.clsRepShowAll,
                tone: KubaButtonTone.outline,
                onPressed: () => onFilter(LevelFilter.all),
              ),
            )
          else
            LevelGrid(
              children: [
                for (final (i, level) in shown.indexed)
                  EtRiseIn(
                    key: ValueKey(level.id),
                    delay: AppMotion.rowStagger * math.min(i, _staggered),
                    child: LevelCard(
                      level: level,
                      family: families[level.id]!,
                      complete: complete,
                      onOpen: () => onOpen(level.id),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  /// Au-delà, les cartes arrivent ensemble.
  static const _staggered = 8;
}

/// Une à quatre cartes par ligne, de même hauteur.
class LevelGrid extends StatelessWidget {
  final List<Widget> children;

  const LevelGrid({super.key, required this.children});

  static int columnsFor(double width) =>
      width >= AppBreakpoints.clsRepCardsFourMin
      ? 4
      : width >= AppBreakpoints.clsRepCardsThreeMin
      ? 3
      : width >= AppBreakpoints.clsRepCardsTwoMin
      ? 2
      : 1;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final columns = columnsFor(
        box.maxWidth / MediaQuery.textScalerOf(context).scale(1),
      );
      return Column(
        spacing: AppSpacing.md,
        children: [
          for (var i = 0; i < children.length; i += columns)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.md,
                children: [
                  for (var j = i; j < i + columns; j++)
                    Expanded(
                      child: j < children.length
                          ? children[j]
                          : const SizedBox.shrink(),
                    ),
                ],
              ),
            ),
        ],
      );
    },
  );
}

class _FadingLine extends StatelessWidget {
  const _FadingLine();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 1,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.bleuArdoise,
            AppColors.bleuArdoise.withValues(alpha: 0),
          ],
        ),
      ),
    ),
  );
}
