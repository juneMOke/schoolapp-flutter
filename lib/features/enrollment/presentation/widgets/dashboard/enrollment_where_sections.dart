import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_stats_card.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_stats.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/enrollment_dashboard_tones.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard/enrollment_cycle_group.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard/enrollment_who_sections.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Où » — un seul bloc pour les cycles et leurs niveaux.
///
/// Il remplace les deux cartes « Répartition par niveau » (niveaux de tous
/// les cycles classés du plus gros au plus petit) et « Par cycle » : on lisait
/// deux fois la même répartition, sans voir quel niveau appartenait à quel
/// cycle. Ici chaque cycle porte son effectif et sa part du total, puis ses
/// niveaux **dans l'ordre scolaire** reçu du serveur. Les cycles arrivent
/// **pliés** : la carte se lit d'abord comme un résumé par cycle, et on déplie
/// celui dont on veut le détail.
///
/// **Cycles et niveaux à zéro sont masqués** : une barre vide n'apprend rien,
/// et le sous-titre annonce combien de cycles et de niveaux sont concernés.
class EnrollmentDistributionSection extends StatefulWidget {
  final CycleDistribution distribution;
  final bool isSingleDay;

  /// Ouvre Première inscription cadré sur un niveau. `null` rend les lignes
  /// non cliquables.
  final void Function(LevelStat level)? onLevelTap;

  /// Actions d'export, posées dans l'en-tête — retirées quand il n'y a rien
  /// à exporter (un PDF d'un tableau vide est une page blanche).
  final List<Widget> exportActions;

  const EnrollmentDistributionSection({
    super.key,
    required this.distribution,
    required this.isSingleDay,
    this.onLevelTap,
    this.exportActions = const [],
  });

  /// Les cycles montrés, chacun avec ses niveaux non vides, dans l'ordre
  /// scolaire.
  static List<({CycleStat cycle, List<LevelStat> levels})> groupsOf(
    CycleDistribution distribution,
  ) => [
    for (final cycle in distribution.cycles)
      if (cycle.total > 0)
        (
          cycle: cycle,
          levels: [
            for (final level in cycle.levels)
              if (level.value > 0) level,
          ],
        ),
  ];

  /// Les niveaux affichés, dans l'ordre de l'écran, pour l'export PDF :
  /// exposés plutôt que recalculés, pour que le document montre la même
  /// chose que la carte.
  static List<LevelStat> levelsOf(CycleDistribution distribution) => [
    for (final group in groupsOf(distribution)) ...group.levels,
  ];

  @override
  State<EnrollmentDistributionSection> createState() =>
      _EnrollmentDistributionSectionState();
}

class _EnrollmentDistributionSectionState
    extends State<EnrollmentDistributionSection> {
  /// Codes des cycles dépliés. Tout est plié à l'ouverture.
  final Set<String> _expanded = {};

  void _toggle(String code) => setState(() {
    if (!_expanded.remove(code)) _expanded.add(code);
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final groups = EnrollmentDistributionSection.groupsOf(widget.distribution);
    final levelCount = groups.fold<int>(0, (n, g) => n + g.levels.length);
    final grandTotal = groups.fold<int>(0, (n, g) => n + g.cycle.total);

    return EteeloStatsCard(
      title: l10n.enrollmentDashboardDistributionTitle,
      tone: EnrollmentDashboardTones.sectionTint('niveau'),
      toneStrength: EnrollmentDashboardTones.sectionStrength('niveau'),
      icon: Icons.school_outlined,
      actionsBeside: true,
      subtitle: groups.isEmpty
          ? null
          : l10n.enrollmentDashboardDistributionSubtitle(
              widget.isSingleDay
                  ? l10n.enrollmentDashboardDistributionToday
                  : l10n.enrollmentDashboardDistributionPeriod,
              l10n.enrollmentDashboardDistributionCycles(groups.length),
              l10n.enrollmentDashboardDistributionLevels(levelCount),
            ),
      actions: groups.isEmpty ? const [] : widget.exportActions,
      child: groups.isEmpty
          ? EnrollmentDashboardNote(text: l10n.enrollmentDashboardLevelEmpty)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < groups.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppDimensions.spacingM),
                  EnrollmentCycleGroup(
                    key: ValueKey(groups[i].cycle.code),
                    cycle: groups[i].cycle,
                    levels: groups[i].levels,
                    grandTotal: grandTotal,
                    expanded: _expanded.contains(groups[i].cycle.code),
                    onToggle: () => _toggle(groups[i].cycle.code),
                    onLevelTap: widget.onLevelTap,
                  ),
                ],
              ],
            ),
    );
  }
}
