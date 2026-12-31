import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/tables/data_table_tone.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/common/hr_page_size_picker.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_list_footer.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une colonne : sa part de la largeur, ou une largeur fixe.
class PayrollColumn {
  final String label;
  final int flex;
  final double? width;
  final bool end;

  const PayrollColumn(this.label, {this.flex = 1, this.end = false})
    : width = null;

  const PayrollColumn.fixed(this.width) : label = '', flex = 0, end = false;

  /// La colonne de l'œil.
  static const eye = PayrollColumn.fixed(AppDimensions.minTouchTarget);
}

/// L'éclat d'une ligne après un geste : laquelle, de quelle couleur.
class PayrollRowFlash {
  final String key;
  final Color color;

  const PayrollRowFlash(this.key, this.color);
}

/// Le tableau terre cuite des écrans RH · Paie v2 : en colonnes, ou en lignes
/// empilées ([stacked]) sur un écran étroit ; un total facultatif, une page à
/// la fois.
class PayrollListTable<T> extends StatefulWidget {
  final List<T> items;
  final List<PayrollColumn> columns;
  final List<Widget> Function(BuildContext context, T item) cells;
  final Widget Function(BuildContext context, T item) stacked;
  final String Function(T item) keyOf;
  final Color? Function(T item)? accent;
  final bool Function(T item)? isSelected;
  final ValueChanged<T>? onTap;
  final Widget? footer;

  /// « 1–10 sur 12 agents ».
  final String Function(AppLocalizations l10n, int from, int to, int total)
  range;

  /// Change avec la question (filtre, recherche) : page 1, lignes rejouées.
  final Object? question;
  final PayrollRowFlash? flash;

  /// Dans une carte déjà ombrée : un simple cadre.
  final bool nested;

  const PayrollListTable({
    super.key,
    required this.items,
    required this.columns,
    required this.cells,
    required this.stacked,
    required this.keyOf,
    required this.range,
    this.accent,
    this.isSelected,
    this.onTap,
    this.footer,
    this.question,
    this.flash,
    this.nested = false,
  });

  /// Étroit : la fenêtre du téléphone, ou une colonne trop serrée.
  static bool isStacked(BuildContext context, double width) =>
      MediaQuery.sizeOf(context).width < AppBreakpoints.detailCompactMax ||
      width < AppBreakpoints.dataTableCardsMax;

  /// Un montant qui compte : gras, chiffres alignés.
  static TextStyle amount([Color? color]) => EteeloColumnTableRow.figures(
    color: color,
    strong: true,
  ).copyWith(fontWeight: FontWeight.w700);

  static final DataTableTone tone = DataTableTone(
    header: AppColors.terreCuite,
    headerInk: AppColors.textOnDark,
    headerInkSorted: AppColors.textOnDark,
    zebra: AppColors.surfaceRaised.withValues(alpha: 0),
    border: AppColors.border,
  );

  @override
  State<PayrollListTable<T>> createState() => _PayrollListTableState<T>();
}

class _PayrollListTableState<T> extends State<PayrollListTable<T>> {
  int _page = 1;
  int _size = HrPageSizePicker.sizes.first;

  static const _padding = EdgeInsets.symmetric(
    horizontal: AppSpacing.lg,
    vertical: AppSpacing.md,
  );

  @override
  void didUpdateWidget(PayrollListTable<T> old) {
    super.didUpdateWidget(old);
    if (old.question != widget.question) _page = 1;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final total = widget.items.length;
    final pages = (total / _size).ceil().clamp(1, total + 1);
    final page = _page.clamp(1, pages);
    final first = (page - 1) * _size;
    final shown = widget.items.skip(first).take(_size).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, box) =>
              PayrollListTable.isStacked(context, box.maxWidth)
              ? _cards(context, shown)
              : _table(context, shown, box.maxWidth),
        ),
        const SizedBox(height: AppSpacing.sm),
        RegisterListFooter(
          range: widget.range(l10n, first + 1, first + shown.length, total),
          size: _size,
          page: page,
          pages: pages,
          onSize: (size) => setState(() {
            _size = size;
            _page = 1;
          }),
          onPage: (value) => setState(() => _page = value),
        ),
      ],
    );
  }

  Widget _cascade(int index, T item, Widget child) => ResultsCascade(
    key: ValueKey(widget.keyOf(item)),
    index: index,
    stagger: AppMotion.rowStagger,
    replayKey: widget.question,
    child: child,
  );

  EteeloColumnTableRow _row(T item, List<double?> widths, List<Widget> cells) {
    final flash = widget.flash;
    final lit = flash?.key == widget.keyOf(item);
    final onTap = widget.onTap;
    return EteeloColumnTableRow(
      widths: widths,
      onTap: onTap == null ? null : () => onTap(item),
      padding: _padding,
      background: widget.isSelected?.call(item) ?? false
          ? AppColors.stateHover
          : null,
      accent: widget.accent?.call(item),
      hoverBackground: AppColors.rowHoverWarm,
      focusOutline: AppColors.orDoux,
      flash: lit ? flash!.color : null,
      flashTrigger: lit ? flash : null,
      cells: cells,
    );
  }

  /// La première colonne prend ce que les autres laissent.
  List<double?> _widths(double width) {
    final columns = widget.columns;
    final fixed = columns.fold<double>(0, (sum, c) => sum + (c.width ?? 0));
    final flex = columns.fold(0, (sum, c) => sum + c.flex);
    final free = width - _padding.horizontal - fixed - 2;
    return [
      null,
      for (final column in columns.skip(1))
        column.width ?? free * column.flex / flex,
    ];
  }

  Widget _table(BuildContext context, List<T> shown, double width) {
    final widths = _widths(width);
    return EteeloColumnTable(
      minWidth: 0,
      widths: widths,
      tone: PayrollListTable.tone,
      raised: true,
      headerPadding: _padding,
      headers: [for (final column in widget.columns) column.label],
      endAligned: {
        for (final (i, column) in widget.columns.indexed)
          if (column.end) i,
      },
      rowCount: shown.length,
      row: (context, i) => _cascade(
        i,
        shown[i],
        _row(shown[i], widths, widget.cells(context, shown[i])),
      ),
      footer: widget.footer,
    );
  }

  Widget _cards(BuildContext context, List<T> shown) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: AppColors.surfaceRaised,
      borderRadius: AppRadius.brLg,
      border: Border.all(color: AppColors.border),
      boxShadow: widget.nested ? null : AppElevation.shadowCard,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, item) in shown.indexed)
          _cascade(
            i,
            item,
            _row(item, const [null], [widget.stacked(context, item)]),
          ),
        ?widget.footer,
      ],
    ),
  );
}
