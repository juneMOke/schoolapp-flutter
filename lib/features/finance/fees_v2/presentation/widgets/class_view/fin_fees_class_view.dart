import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_schedule_data.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/rules/fee_schedule_rules.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fin_fees_state.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/class_view/compare_panel.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/class_view/fees_panel.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/class_view/schedule_panel.dart';

/// La vue « Par classe » sous le bandeau : les frais et l'échéancier côte à
/// côte dès 1080 (empilés en dessous), puis la comparaison du cycle.
class FinFeesClassView extends StatefulWidget {
  final FeeScheduleData data;
  final FinFeesState state;
  final DateTime today;
  final bool online;
  final VoidCallback? onCreate;
  final void Function(String feeItemId)? onEdit;
  final ValueChanged<String> onToggle;
  final ValueChanged<ScheduleFilter> onFilter;
  final void Function(String feeItemId, int? rank) onFind;
  final ValueChanged<String> onLevel;

  const FinFeesClassView({
    super.key,
    required this.data,
    required this.state,
    required this.today,
    required this.online,
    required this.onCreate,
    required this.onEdit,
    required this.onToggle,
    required this.onFilter,
    required this.onFind,
    required this.onLevel,
  });

  @override
  State<FinFeesClassView> createState() => _FinFeesClassViewState();
}

class _FinFeesClassViewState extends State<FinFeesClassView> {
  /// Le frais survolé (M2) : ses échéances restent vives, les autres pâlissent.
  String? _hovered;

  void _hover(String? id) {
    if (_hovered != id) setState(() => _hovered = id);
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final levelId = widget.state.levelId;
    final cycle = levelId == null ? null : data.cycleOfLevel(levelId);
    if (levelId == null || cycle == null) return const SizedBox.shrink();
    final fees = FeeScheduleRules.classFees(data.items, levelId);
    final feesPanel = FeesPanel(
      data: data,
      levelName: data.levelName(levelId) ?? '',
      fees: fees,
      state: widget.state,
      today: widget.today,
      online: widget.online,
      onCreate: widget.onCreate,
      onEdit: widget.onEdit,
      onToggle: widget.onToggle,
      onHover: _hover,
      hoveredFee: _hovered,
      onFind: widget.onFind,
    );
    final schedule = SchedulePanel(
      data: data,
      fees: fees,
      filter: widget.state.filter,
      today: widget.today,
      hoveredFee: _hovered,
      onFilter: widget.onFilter,
      highlight: widget.state.highlight,
      onHover: _hover,
      onFind: (id) => widget.onFind(id, null),
    );
    final compare = ComparePanel(
      data: data,
      cycle: cycle,
      levelId: levelId,
      onLevel: widget.onLevel,
    );
    return LayoutBuilder(
      builder: (context, c) {
        final side = c.maxWidth >= AppBreakpoints.finFeesSideBySideMin;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (side)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 11, child: feesPanel),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(flex: 10, child: schedule),
                ],
              )
            else ...[
              feesPanel,
              const SizedBox(height: AppSpacing.lg),
              schedule,
            ],
            if (fees.isNotEmpty || cycle.levels.length > 1) ...[
              const SizedBox(height: AppSpacing.lg),
              compare,
            ],
          ],
        );
      },
    );
  }
}
