import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_codes.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_stats.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/palmares_charts.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/palmares_grid.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/palmares_grid_cells.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/palmares_kpis.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/palmares_leaders_card.dart';

/// Le palmarès en tableau de bord : les chiffres, les branches, la tête de
/// classe, la répartition, puis la grille. Tout vient de la même réponse que
/// le PDF ; seuls la branche de tri et le contenu des cases sont d'ici.
class PalmaresBoard extends StatefulWidget {
  final Palmares palmares;

  const PalmaresBoard({super.key, required this.palmares});

  @override
  State<PalmaresBoard> createState() => _PalmaresBoardState();
}

class _PalmaresBoardState extends State<PalmaresBoard> {
  PalmaresCellMode _mode = PalmaresCellMode.both;
  String? _sorted;
  late PalmaresStats _stats;
  late Map<String, String> _codes;

  @override
  void initState() {
    super.initState();
    _derive();
  }

  @override
  void didUpdateWidget(PalmaresBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.palmares == widget.palmares) return;
    _derive();
    // Une autre portée garde la branche choisie si elle y figure encore.
    if (!widget.palmares.branches.any((b) => b.ligneId == _sorted)) {
      _sorted = null;
    }
  }

  void _derive() {
    _stats = PalmaresStats.of(widget.palmares);
    _codes = PalmaresCodes.of(widget.palmares.branches);
  }

  void _sort(String ligneId) =>
      setState(() => _sorted = _sorted == ligneId ? null : ligneId);

  @override
  Widget build(BuildContext context) {
    final palmares = widget.palmares;
    final branches = PalmaresBranchesCard(
      stats: _stats,
      codes: _codes,
      sortedLigneId: _sorted,
      onSort: _sort,
    );
    final leaders = PalmaresLeadersCard(
      ranked: _stats.ranked,
      scope: palmares.entete.porteeLibelle,
    );
    final distribution = PalmaresDistributionCard(stats: _stats);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PalmaresKpis(stats: _stats),
        const SizedBox(height: AppSpacing.sectionGap),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < AppBreakpoints.sideBySideMin) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  branches,
                  const SizedBox(height: AppSpacing.sectionGap),
                  leaders,
                  const SizedBox(height: AppSpacing.sectionGap),
                  distribution,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 2, child: branches),
                const SizedBox(width: AppSpacing.sectionGap),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      leaders,
                      const SizedBox(height: AppSpacing.sectionGap),
                      distribution,
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        PalmaresGrid(
          palmares: palmares,
          codes: _codes,
          mode: _mode,
          onMode: (mode) => setState(() => _mode = mode),
          sortedLigneId: _sorted,
          onSort: _sort,
        ),
      ],
    );
  }
}
