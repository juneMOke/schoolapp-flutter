import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_item.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_schedule_data.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fin_fees_state.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/grid/grid_cycle_panel.dart';

/// La vue « Grille de l'école » : un panneau par cycle, dans l'ordre de
/// l'école.
class FinFeesGridView extends StatelessWidget {
  final FeeScheduleData data;

  /// La case que l'on vient d'enregistrer (M6).
  final FinFeesHighlight? highlight;
  final bool online;
  final ValueChanged<String> onLevel;

  /// Création préremplie des classes d'un cycle ; `null` : lecture seule.
  final void Function(String cycleId)? onCreateForCycle;
  final void Function(FeeItem item, String levelId)? onCell;

  const FinFeesGridView({
    super.key,
    required this.data,
    this.highlight,
    required this.online,
    required this.onLevel,
    required this.onCreateForCycle,
    required this.onCell,
  });

  @override
  Widget build(BuildContext context) {
    final create = onCreateForCycle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, cycle) in data.cycles.indexed)
          if (cycle.levels.isNotEmpty) ...[
            if (i > 0) const SizedBox(height: AppSpacing.lg),
            GridCyclePanel(
              key: ValueKey(cycle.group.id),
              data: data,
              highlight: highlight,
              cycle: cycle,
              online: online,
              onLevel: onLevel,
              onCreateForCycle: create == null
                  ? null
                  : () => create(cycle.group.id),
              onCell: onCell,
            ),
          ],
      ],
    );
  }
}
