import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_scroll_reveal.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_figures.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/cubit/classes_dash_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_cycles_panel.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_levels_panel.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_table_panel.dart';

/// Les trois blocs sous le bandeau.
class ClassesDashBlocks extends StatefulWidget {
  final ClassDashFigures figures;
  final ValueChanged<ClassDashRow> onClass;

  const ClassesDashBlocks({
    super.key,
    required this.figures,
    required this.onClass,
  });

  @override
  State<ClassesDashBlocks> createState() => ClassesDashBlocksState();
}

class ClassesDashBlocksState extends State<ClassesDashBlocks> {
  final _chart = GlobalKey();
  final _table = GlobalKey();

  void showTable() => _scrollTo(_table);

  void _scrollTo(GlobalKey target) {
    final context = target.currentContext;
    if (context == null) return;
    Scrollable.ensureVisible(
      context,
      duration: etDuration(context, AppMotion.pop),
      curve: AppMotion.glide,
    );
  }

  @override
  Widget build(BuildContext context) {
    final dash = context.watch<ClassesDashCubit>();
    final state = dash.state;
    final figures = widget.figures;
    final chartCycle = figures.chartCycle(state.chartCycle);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        EteeloScrollReveal(
          index: 1,
          child: ClassDashCyclesPanel(
            figures: figures,
            openCycle: state.openCycle,
            onToggle: dash.toggleCycle,
            onChart: (key) {
              dash.showChart(key);
              _scrollTo(_chart);
            },
            onFilter: (key) {
              dash.filterCycle(key);
              _scrollTo(_table);
            },
            onClass: widget.onClass,
          ),
        ),
        if (chartCycle != null)
          KeyedSubtree(
            key: _chart,
            child: EteeloScrollReveal(
              index: 2,
              child: ClassDashLevelsPanel(
                figures: figures,
                cycle: chartCycle,
                onCycle: dash.showChart,
                onClass: widget.onClass,
              ),
            ),
          ),
        KeyedSubtree(
          key: _table,
          child: EteeloScrollReveal(
            index: 3,
            child: ClassDashTablePanel(
              figures: figures,
              question: state.question,
              onCycle: dash.filterCycle,
              onSearch: dash.search,
              onSort: dash.sortBy,
              onPage: dash.goTo,
              onSize: dash.setSize,
              onClass: widget.onClass,
            ),
          ),
        ),
      ],
    );
  }
}
