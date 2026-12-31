import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/charts/chart_entrance.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/widgets/evolution/expense_bar_tooltip.dart';

/// Un mois du graphique : son montant en tête, ses parts empilées de bas en
/// haut, et ce que dit sa bulle.
class PayrollMonthColumn {
  final String label;
  final String value;
  final List<(int cents, Color color)> parts;
  final String title;
  final List<String> lines;
  final bool selected;

  const PayrollMonthColumn({
    required this.label,
    required this.value,
    required this.parts,
    required this.title,
    required this.lines,
    this.selected = false,
  });

  int get total => parts.fold(0, (sum, part) => sum + part.$1);
}

/// Des colonnes empilées, une par mois. Le survol et le focus clavier
/// montrent la bulle et pâlissent les autres ; toucher le mois affiché la
/// montre aussi, toucher un autre mois l'ouvre.
class PayrollMonthColumns extends StatefulWidget {
  final List<PayrollMonthColumn> columns;
  final double plotHeight;

  /// `null` : des colonnes à lire, pas à toucher.
  final ValueChanged<int>? onOpen;

  const PayrollMonthColumns({
    super.key,
    required this.columns,
    this.plotHeight = AppDimensions.payrollTbPlot,
    this.onOpen,
  });

  @override
  State<PayrollMonthColumns> createState() => _PayrollMonthColumnsState();
}

class _PayrollMonthColumnsState extends State<PayrollMonthColumns> {
  int? _active;

  @override
  void didUpdateWidget(PayrollMonthColumns old) {
    super.didUpdateWidget(old);
    if (old.columns.length != widget.columns.length) _active = null;
  }

  void _hover(int index, bool on) => setState(
    () => _active = on
        ? index
        : _active == index
        ? null
        : _active,
  );

  void _tap(int index) {
    if (widget.columns[index].selected) {
      setState(() => _active = _active == index ? null : index);
    } else {
      widget.onOpen?.call(index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final columns = widget.columns;
    final top = columns.fold(0, (max, c) => c.total > max ? c.total : max);
    return LayoutBuilder(
      builder: (context, box) => Stack(
        clipBehavior: Clip.none,
        children: [
          ChartEntrance(
            stagger: AppMotion.dashBarStagger,
            count: columns.length,
            builder: (context, motion) => Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final (index, column) in columns.indexed)
                  Expanded(
                    child: _Column(
                      column: column,
                      height: top == 0
                          ? 0
                          : widget.plotHeight * column.total / top,
                      plot: widget.plotHeight,
                      grown: motion.lerpValueAt(index, 1),
                      faded: _active != null && _active != index,
                      onHover: (on) => _hover(index, on),
                      onTap: widget.onOpen == null ? null : () => _tap(index),
                    ),
                  ),
              ],
            ),
          ),
          if (_active case final index? when index < columns.length)
            _tooltip(index, box.maxWidth),
        ],
      ),
    );
  }

  Widget _tooltip(int index, double width) {
    final slot = width / widget.columns.length;
    final tip = AppDimensions.payrollTbTooltip.clamp(0, width).toDouble();
    return Positioned(
      left: (slot * (index + 0.5) - tip / 2).clamp(0, width - tip).toDouble(),
      width: tip,
      top: 0,
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: ExpenseBarTooltip(
            title: widget.columns[index].title,
            lines: widget.columns[index].lines,
            action: null,
          ),
        ),
      ),
    );
  }
}

class _Column extends StatelessWidget {
  final PayrollMonthColumn column;
  final double height;
  final double plot;
  final double grown;
  final bool faded;
  final ValueChanged<bool> onHover;
  final VoidCallback? onTap;

  const _Column({
    required this.column,
    required this.height,
    required this.plot,
    required this.grown,
    required this.faded,
    required this.onHover,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.labelSmall;
    final content = AnimatedOpacity(
      opacity: faded ? AppDimensions.payrollTbFaded : 1,
      duration: etDuration(context, AppMotion.fast),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            column.value,
            maxLines: 1,
            style: style.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          FractionallySizedBox(
            widthFactor: AppDimensions.payrollTbColumnFill,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppDimensions.payrollTbColumnMax,
                ),
                child: _bar(),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            column.label,
            maxLines: 1,
            style: style.copyWith(
              color: column.selected
                  ? AppColors.terreCuite
                  : AppColors.textMutedAa,
              fontWeight: column.selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
    final spoken = [column.title, ...column.lines].join(', ');
    if (onTap == null) {
      return Semantics(label: spoken, excludeSemantics: true, child: content);
    }
    return Semantics(
      button: true,
      selected: column.selected,
      label: spoken,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        onHover: onHover,
        onFocusChange: onHover,
        borderRadius: AppRadius.brMd,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: content,
        ),
      ),
    );
  }

  /// Le contour du mois affiché vit dans une marge réservée à tous : passer
  /// d'un mois à l'autre ne décale rien.
  Widget _bar() => Container(
    padding: const EdgeInsets.all(AppDimensions.payrollTbColumnRing),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(
        AppDimensions.payrollTbColumnRadius + AppDimensions.payrollTbColumnRing,
      ),
      border: Border.all(
        color: column.selected ? AppColors.terreCuite : Colors.transparent,
        width: 2,
      ),
    ),
    child: ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppDimensions.payrollTbColumnRadius),
        bottom: Radius.circular(AppDimensions.depTdbBarRadius),
      ),
      child: SizedBox(
        height: height * grown,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (cents, color) in column.parts.reversed)
              if (cents > 0)
                Expanded(
                  flex: _weight(cents),
                  child: ColoredBox(color: color),
                ),
          ],
        ),
      ),
    ),
  );

  /// Au millième du total : un poids entier, sans dépassement sur des francs.
  int _weight(int cents) =>
      (cents * 1000 / column.total).round().clamp(1, 1000);
}
