import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_list_request.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_env.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_look.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_parts.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_rail.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/home/class_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les cartes des classes, par cycle puis niveau.
class ClassesPanel extends StatelessWidget {
  final ClassesBoard board;
  final BoardCycle cycle;

  /// `null` : tous les niveaux du cycle.
  final BoardLevel? level;
  final ValueChanged<String> onCycle;
  final ValueChanged<String?> onLevel;
  final ValueChanged<BoardClass> onOpen;
  final Future<void> Function(
    BoardClass classroom,
    ClassListFormat format,
    VoidCallback retry,
  )
  onDownload;

  /// L'export du cycle ou du niveau montré.
  final VoidCallback onExport;

  const ClassesPanel({
    super.key,
    required this.board,
    required this.cycle,
    required this.level,
    required this.onCycle,
    required this.onLevel,
    required this.onOpen,
    required this.onDownload,
    required this.onExport,
  });

  static int _classesOf(BoardCycle cycle) =>
      cycle.levels.fold(0, (sum, l) => sum + l.classes.length);

  /// « PRIM » ne distinguerait pas deux cycles primaires.
  bool _aloneInFamily(BoardCycle cycle) =>
      board.cycles.where((c) => c.family == cycle.family).length == 1;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final narrow = ListsEnv.isNarrow(context);
    final look = CycleLook.of(cycle.family);
    final levels = level == null ? cycle.levels : [level!];
    final cards = [
      for (final l in levels)
        for (final c in l.classes)
          ClassCard(
            key: ValueKey(c.id),
            level: l,
            classroom: c,
            family: cycle.family,
            onOpen: () => onOpen(c),
            onDownload: (format, retry) => onDownload(c, format, retry),
          ),
    ];
    final students = levels.fold(0, (sum, l) => sum + l.placedLoad.total);
    return ListsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _head(l10n, narrow, hasStudents: students > 0),
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: AppSpacing.md),
          _rail(
            l10n.clsListCycle,
            narrow,
            ListsRail<String>(
              semanticsLabel: l10n.clsListCycle,
              accent: look.color,
              selected: ListsText.cycleId(cycle),
              onSelected: onCycle,
              options: [
                for (final c in board.cycles)
                  RailOption(
                    ListsText.cycleId(c),
                    narrow && _aloneInFamily(c)
                        ? ListsText.cycleShort(l10n, c)
                        : ListsText.cycle(l10n, c),
                    spoken: ListsText.cycle(l10n, c),
                    icon: CycleLook.of(c.family).icon,
                    count: _classesOf(c),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _rail(
            l10n.clsListLevel,
            narrow,
            ListsRail<String?>(
              semanticsLabel: l10n.clsListLevel,
              accent: look.color,
              selected: level?.id,
              onSelected: onLevel,
              options: [
                RailOption(
                  null,
                  l10n.clsListAllLevels,
                  count: _classesOf(cycle),
                ),
                for (final l in cycle.levels)
                  RailOption(l.id, l.name, count: l.classes.length),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _trail(l10n, look, cards.length, students),
          const SizedBox(height: AppSpacing.sm),
          _grid(cards),
        ],
      ),
    );
  }

  Widget _head(
    AppLocalizations l10n,
    bool narrow, {
    required bool hasStudents,
  }) {
    final text = Row(
      children: [
        Container(
          width: AppDimensions.clsListMedallion,
          height: AppDimensions.clsListMedallion,
          decoration: BoxDecoration(
            color: AppColors.bleuArdoiseSoft,
            borderRadius: AppRadius.brSm,
            border: Border.all(color: AppColors.border),
          ),
          child: const Icon(
            Icons.grid_view_outlined,
            size: AppDimensions.hrInsightIconSize,
            color: AppColors.bleuArdoise,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.clsListClassesTitle,
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.financeInk,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                l10n.clsListClassesSubtitle,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
    final button = KubaButton(
      label: level == null
          ? l10n.clsListDownloadCycle
          : l10n.clsListDownloadLevel,
      icon: Icons.file_download_outlined,
      tone: KubaButtonTone.outline,
      quietWhenDisabled: true,
      height: AppDimensions.minTouchTarget,
      onPressed: hasStudents ? onExport : null,
    );
    return narrow
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.md,
            children: [text, button],
          )
        : Row(
            spacing: AppSpacing.lg,
            children: [
              Expanded(child: text),
              button,
            ],
          );
  }

  Widget _rail(String label, bool narrow, Widget rail) {
    final caption = Text(
      label,
      style: AppTypography.labelMedium.copyWith(
        color: AppColors.textSecondary,
        fontWeight: FontWeight.w600,
      ),
    );
    return narrow
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [caption, rail],
          )
        : Row(
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: AppDimensions.clsListRailLabel,
                ),
                child: caption,
              ),
              const SizedBox(width: AppSpacing.md),
              Flexible(child: rail),
            ],
          );
  }

  Widget _trail(
    AppLocalizations l10n,
    CycleLook look,
    int classes,
    int students,
  ) => Row(
    children: [
      Icon(look.icon, size: AppDimensions.detailMiniIconSize, color: look.ink),
      const SizedBox(width: AppSpacing.sm),
      Expanded(
        child: Text(
          [
            [
              ListsText.cycle(l10n, cycle),
              if (level case final level?) level.name,
            ].join(' › '),
            l10n.clsListTrailCount(classes, students),
          ].join(' · '),
          style: AppTypography.labelMedium.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ],
  );

  /// Des rangées de cartes d'égale hauteur : une, deux, trois ou quatre.
  Widget _grid(List<Widget> cards) => LayoutBuilder(
    builder: (context, box) {
      final width = box.maxWidth;
      final columns = width >= AppBreakpoints.classesGridFourColMin
          ? 4
          : ((width + AppSpacing.md) /
                    (AppDimensions.clsListCardMin + AppSpacing.md))
                .floor()
                .clamp(1, 3);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          for (var i = 0; i < cards.length; i += columns)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.md,
                children: [
                  for (var j = i; j < i + columns; j++)
                    Expanded(
                      child: j < cards.length
                          ? cards[j]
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
