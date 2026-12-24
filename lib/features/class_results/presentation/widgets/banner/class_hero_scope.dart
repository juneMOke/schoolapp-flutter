import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/banner/results_banner_controls.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_scope_catalog.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_frame.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le choix de la classe (R2) : Cycle, Niveau, puis une pastille par classe
/// du niveau avec sa moyenne sur le même temps. Changer de cycle ou de
/// niveau ouvre sa première classe : le bandeau ne nomme jamais une classe
/// d'un autre niveau.
class ClassHeroScope extends StatelessWidget {
  final ResultsScopeCatalog catalog;
  final String classroomId;

  /// Les moyennes du serveur ; vides pendant un chargement.
  final List<ClassResultsLevelClass> levelClasses;
  final ValueChanged<String> onClassroom;

  /// Au palmarès, une pastille dit l'état de sa classe — cadenas définitif,
  /// horloge provisoire — au lieu de sa moyenne.
  final bool showStates;

  const ClassHeroScope({
    super.key,
    required this.catalog,
    required this.classroomId,
    required this.levelClasses,
    required this.onClassroom,
    this.showStates = false,
  });

  void _openFirst(Iterable<ResultsScopeItem> levels) {
    final ids = {for (final l in levels) l.id};
    final room = catalog.classrooms
        .where((c) => ids.contains(c.parentId))
        .firstOrNull;
    if (room != null && room.id != classroomId) onClassroom(room.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final room = catalog.classrooms
        .where((c) => c.id == classroomId)
        .firstOrNull;
    final levelId = room?.parentId;
    final cycleId = catalog.levels
        .where((l) => l.id == levelId)
        .firstOrNull
        ?.parentId;
    final filled = {for (final c in catalog.classrooms) c.parentId};
    final levels = [
      for (final l in catalog.levelsOf(cycleId))
        if (filled.contains(l.id)) l,
    ];
    final cycles = ResultsBannerSelect<String>(
      semanticsLabel: l10n.rclPickCycle,
      placeholder: l10n.rclPickCycle,
      options: [for (final c in catalog.cycles) (value: c.id, label: c.label)],
      value: cycleId,
      onChanged: (id) {
        if (id != cycleId) _openFirst(catalog.levelsOf(id));
      },
    );
    final levelSelect = ResultsBannerSelect<String>(
      semanticsLabel: l10n.rclPickLevel,
      placeholder: l10n.rclPickLevel,
      options: [for (final l in levels) (value: l.id, label: l.label)],
      value: levelId,
      onChanged: (id) {
        if (id != levelId) _openFirst(levels.where((l) => l.id == id));
      },
    );
    final byId = {for (final c in levelClasses) c.classroomId: c};
    final chips = [
      for (final c in catalog.classroomsOf(levelId))
        ResultsBannerChip(
          label: c.label,
          detail: showStates || byId[c.id]?.moyenne == null
              ? null
              : l10n.rclPercent(ResultsFormat.whole(byId[c.id]!.moyenne)),
          leading: !showStates
              ? null
              : switch (byId[c.id]?.provisoire) {
                  false => Icons.lock_outline_rounded,
                  true => Icons.schedule_rounded,
                  null => null,
                },
          leadingLabel: byId[c.id]?.provisoire == true
              ? l10n.rplStatusProvisional
              : l10n.rplStatusFinal,
          selected: c.id == classroomId,
          onTap: () => onClassroom(c.id),
        ),
    ];
    if (ResultsHeroFrame.isNarrow(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Row(
            children: [
              Expanded(child: cycles),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: levelSelect),
            ],
          ),
          // Les pastilles défilent de côté (spec §04).
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(spacing: AppDimensions.rdFriseCellGap, children: chips),
          ),
        ],
      );
    }
    final scale = MediaQuery.textScalerOf(context).scale(1);
    Widget sized(Widget child) =>
        // Le nom du cycle se lit en entier tant qu'il tient.
        ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: AppDimensions.rcvSelect * scale,
            maxWidth: AppDimensions.resultsBannerSelectMax * scale,
          ),
          child: IntrinsicWidth(child: child),
        );
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        sized(cycles),
        sized(levelSelect),
        const SizedBox(
          height: AppDimensions.rdStateIcon * 2,
          child: VerticalDivider(
            width: AppSpacing.sm,
            color: AppColors.resultsBannerLine,
          ),
        ),
        Wrap(
          spacing: AppDimensions.rdFriseCellGap,
          runSpacing: AppSpacing.sm,
          children: chips,
        ),
      ],
    );
  }
}
