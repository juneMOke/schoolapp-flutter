import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_tab_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_frame.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_tab_bar.dart';

/// Les trois onglets du tableau de bord (R4).
class ResultsHeroTabs extends StatelessWidget {
  final ResultsTab selected;

  /// Les classes pas prêtes : le badge rouge du Remplissage.
  final int toComplete;
  final ValueChanged<ResultsTab> onSelected;

  const ResultsHeroTabs({
    super.key,
    required this.selected,
    required this.toComplete,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final filling = ResultsHeroFrame.isNarrow(context)
        ? l10n.rdTabFillingShort
        : l10n.rdTabFilling;
    return ResultsHeroTabBar<ResultsTab>(
      selected: selected,
      semanticsLabel: l10n.rdTabs,
      onSelected: onSelected,
      tabs: [
        ResultsHeroTab(
          value: ResultsTab.filling,
          icon: Icons.edit_outlined,
          label: l10n.rdTabFilling,
          short: l10n.rdTabFillingShort,
          flex: 3,
          badge: toComplete,
          badgeLabel: l10n.rdTabBadge(filling, toComplete),
        ),
        ResultsHeroTab(
          value: ResultsTab.stats,
          icon: Icons.grid_view_outlined,
          label: l10n.rdTabStats,
          short: l10n.rdTabStatsShort,
          flex: 2,
        ),
        ResultsHeroTab(
          value: ResultsTab.closing,
          icon: Icons.lock_outline_rounded,
          label: l10n.rdTabClosing,
          short: l10n.rdTabClosingShort,
          flex: 2,
        ),
      ],
    );
  }
}
