import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/compare_columns.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_look.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/dashboard/compare_cells.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La grille : la colonne des écoles ne bouge pas, les indicateurs défilent.
/// Les deux moitiés partagent les mêmes hauteurs de ligne.
class CompareTable extends StatefulWidget {
  final CompareGrid grid;
  final Map<String, SchoolLook> looks;
  final List<CompareColumn> columns;
  final CompareSort sort;
  final bool narrow;
  final ValueChanged<CompareSort> onSort;
  final ValueChanged<String> onSheet;
  final void Function(String schoolId, String landing)? onOpen;

  const CompareTable({
    super.key,
    required this.grid,
    required this.looks,
    required this.columns,
    required this.sort,
    required this.narrow,
    required this.onSort,
    required this.onSheet,
    required this.onOpen,
  });

  @override
  State<CompareTable> createState() => _CompareTableState();
}

class _CompareTableState extends State<CompareTable> {
  static const double _cellWidth = 124;

  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Au bout de la grille, la flèche s'en va.
  bool _atEnd = false;

  bool _onMetrics(ScrollMetrics metrics) {
    final atEnd = metrics.pixels >= metrics.maxScrollExtent - 1;
    if (atEnd != _atEnd) {
      // Les dimensions s'annoncent pendant la mise en page.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _atEnd = atEnd);
      });
    }
    return false;
  }

  /// Un taux et un dû PAR monnaie demandent plus de place qu'un nombre.
  static double _share(CompareColumn column) =>
      column == CompareColumn.recovery ? 1.45 : 1;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Le grand texte agrandit les lignes et les colonnes, il ne se rogne pas.
    double scaled(double value) =>
        MediaQuery.textScalerOf(context).scale(value);
    final sizes = CompareSizes(
      head: scaled(55),
      total: scaled(50),
      row: scaled(53),
      cell: scaled(_cellWidth),
      name: widget.narrow ? scaled(112) : 250,
    );
    final schools = [
      for (final s in widget.grid.sorted(widget.sort))
        if (widget.looks.containsKey(s.id)) s,
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final room = constraints.maxWidth - sizes.name - 3;
        final shares = widget.columns.fold(0.0, (sum, c) => sum + _share(c));
        final wanted = sizes.cell * shares;
        final scrolls = wanted > room;
        final unit = scrolls ? sizes.cell : room / shares;
        double cellWidth(CompareColumn column) => unit * _share(column);
        final table = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CompareHeadRow(
              grid: widget.grid,
              columns: widget.columns,
              sort: widget.sort,
              height: sizes.head,
              width: cellWidth,
              onSort: widget.onSort,
            ),
            CompareTotalRow(
              grid: widget.grid,
              columns: widget.columns,
              height: sizes.total,
              width: cellWidth,
            ),
            for (final school in schools)
              CompareSchoolRow(
                look: widget.looks[school.id]!,
                grid: widget.grid,
                school: school,
                columns: widget.columns,
                height: sizes.row,
                width: cellWidth,
                onOpen: widget.onOpen,
              ),
          ],
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: const BoxDecoration(borderRadius: AppRadius.brMd),
              foregroundDecoration: BoxDecoration(
                borderRadius: AppRadius.brMd,
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CompareNames(
                    schools: [for (final s in schools) widget.looks[s.id]!],
                    sizes: sizes,
                    narrow: widget.narrow,
                    onSheet: widget.onSheet,
                  ),
                  Expanded(
                    child: Stack(
                      children: [
                        NotificationListener<ScrollMetricsNotification>(
                          onNotification: (n) => _onMetrics(n.metrics),
                          child: NotificationListener<ScrollUpdateNotification>(
                            onNotification: (n) => _onMetrics(n.metrics),
                            child: SingleChildScrollView(
                              controller: _scroll,
                              scrollDirection: Axis.horizontal,
                              child: table,
                            ),
                          ),
                        ),
                        if (scrolls && !_atEnd)
                          Positioned(
                            top: 0,
                            right: 0,
                            bottom: 0,
                            child: _Next(onTap: () => _next(unit)),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (scrolls)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Text(
                  l10n.msGridHint,
                  style: AppTextStyles.body.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textMutedAa,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  void _next(double step) {
    final target = (_scroll.offset + 2 * step).clamp(
      0.0,
      _scroll.position.maxScrollExtent,
    );
    if (etReduceMotion(context)) {
      _scroll.jumpTo(target);
    } else {
      _scroll.animateTo(
        target,
        duration: AppMotion.layout,
        curve: AppMotion.outCurve,
      );
    }
  }
}

class CompareSizes {
  final double head;
  final double total;
  final double row;
  final double cell;
  final double name;

  const CompareSizes({
    required this.head,
    required this.total,
    required this.row,
    required this.cell,
    required this.name,
  });
}

/// Le bord droit s'estompe tant qu'il reste des colonnes, et y mène.
class _Next extends StatelessWidget {
  final VoidCallback onTap;

  const _Next({required this.onTap});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [
          AppColors.surfaceRaised.withValues(alpha: 0),
          AppColors.surfaceRaised,
        ],
      ),
    ),
    child: Center(
      child: IconButton(
        tooltip: AppLocalizations.of(context)!.msNextColumns,
        onPressed: onTap,
        icon: const Icon(
          Icons.chevron_right_rounded,
          color: AppColors.bleuProfond,
        ),
      ),
    ),
  );
}
