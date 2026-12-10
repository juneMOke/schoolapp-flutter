import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_segmented.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_page_address.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les onglets (I3) : la bascule segmentée des pages Résultats (maquette).
/// « Meilleurs élèves » n’existe que pour qui a
/// `academics.stats.read` (PD3).
class PalmaresTabs extends StatelessWidget {
  final PalmaresTab value;
  final bool showLeaders;
  final ValueChanged<PalmaresTab> onChanged;

  const PalmaresTabs({
    super.key,
    required this.value,
    required this.showLeaders,
    required this.onChanged,
  });

  static String label(AppLocalizations l10n, PalmaresTab tab) => switch (tab) {
    PalmaresTab.byClass => l10n.rplTabByClass,
    PalmaresTab.grid => l10n.rplTabGrid,
    PalmaresTab.leaders => l10n.rplTabLeaders,
    PalmaresTab.branches => l10n.rplTabBranches,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, constraints) => Align(
        alignment: AlignmentDirectional.centerStart,
        child: ResultsSegmented<PalmaresTab>(
          value: value,
          onChanged: onChanged,
          // Au téléphone, « Grille des notes » passe sur deux lignes
          // plutôt que d'être rognée (maquette p-classe).
          labelMaxLines:
              constraints.maxWidth < AppBreakpoints.palmaresCompactMax ? 2 : 1,
          options: [
            for (final tab in PalmaresTab.values)
              if (tab != PalmaresTab.leaders || showLeaders)
                (tab, label(l10n, tab)),
          ],
        ),
      ),
    );
  }
}
