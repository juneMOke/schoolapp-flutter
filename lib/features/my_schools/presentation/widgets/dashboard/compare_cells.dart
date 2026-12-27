import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/compare_columns.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_look.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_tones.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/dashboard/compare_table.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/school_badge.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

const _line = BorderSide(color: AppColors.border);

Color _groupColor(CompareGroup group) => switch (group) {
  CompareGroup.students => AppColors.bleuArdoise,
  CompareGroup.money => AppColors.vertSavane,
  CompareGroup.staff => AppColors.schoolLakeStart,
  CompareGroup.pedagogy => AppColors.schoolPlumStart,
  CompareGroup.usage => AppColors.schoolBronzeStart,
};

TextStyle _value(Color color) => AppTextStyles.moneyTabular.copyWith(
  fontWeight: FontWeight.w700,
  letterSpacing: 0,
  height: 1.25,
  color: color,
);

TextStyle _note(Color color) => AppTextStyles.caption.copyWith(
  fontSize: 11.5,
  letterSpacing: 0,
  height: 1.3,
  fontWeight: FontWeight.w400,
  color: color,
);

/// La colonne fixe : « Ensemble », puis chaque école, dont le nom ouvre la
/// fiche.
class CompareNames extends StatelessWidget {
  final List<SchoolLook> schools;
  final CompareSizes sizes;
  final bool narrow;
  final ValueChanged<String> onSheet;

  const CompareNames({
    super.key,
    required this.schools,
    required this.sizes,
    required this.narrow,
    required this.onSheet,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      width: sizes.name,
      decoration: const BoxDecoration(
        border: Border(right: BorderSide(color: AppColors.border, width: 2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: sizes.head,
            color: AppColors.finCollectNextWash,
            alignment: AlignmentDirectional.bottomStart,
            padding: const EdgeInsets.fromLTRB(12, 0, 8, 9),
            child: Text(
              l10n.msColSchool,
              style: _note(
                AppColors.finCollectNextInk,
              ).copyWith(fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
          ),
          Container(
            height: sizes.total,
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: _line, bottom: _line),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.msAll,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _value(AppColors.bleuProfond),
                ),
                Text(
                  l10n.msAllNote(l10n.msSchoolCount(schools.length)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _note(AppColors.textMutedAa),
                ),
              ],
            ),
          ),
          for (final look in schools) _name(look, l10n),
        ],
      ),
    );
  }

  Widget _name(SchoolLook look, AppLocalizations l10n) => Semantics(
    button: true,
    label: '${look.school.name}, ${l10n.msSheet}',
    excludeSemantics: true,
    onTap: () => onSheet(look.school.id),
    child: InkWell(
      onTap: () => onSheet(look.school.id),
      child: Container(
        height: sizes.row,
        decoration: const BoxDecoration(border: Border(bottom: _line)),
        padding: const EdgeInsets.symmetric(horizontal: 9),
        child: Row(
          children: [
            SchoolBadge(look: look, size: narrow ? 24 : 30),
            SizedBox(width: narrow ? 6 : 9),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    look.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _value(
                      AppColors.bleuProfond,
                    ).copyWith(fontSize: narrow ? 13 : 14),
                  ),
                  if (!narrow && look.site.isNotEmpty)
                    Text(
                      look.shortName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _note(
                        AppColors.textMutedAa,
                      ).copyWith(fontSize: 12),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Les titres : le groupe au premier de ses colonnes, puis le nom qui trie.
class CompareHeadRow extends StatelessWidget {
  final CompareGrid grid;
  final List<CompareColumn> columns;
  final CompareSort sort;
  final double height;
  final double Function(CompareColumn column) width;
  final ValueChanged<CompareSort> onSort;

  const CompareHeadRow({
    super.key,
    required this.grid,
    required this.columns,
    required this.sort,
    required this.height,
    required this.width,
    required this.onSort,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        for (final (index, column) in columns.indexed)
          _head(
            column,
            isFirst: index == 0 || columns[index - 1].group != column.group,
            l10n: l10n,
          ),
      ],
    );
  }

  Widget _head(
    CompareColumn column, {
    required bool isFirst,
    required AppLocalizations l10n,
  }) {
    final color = _groupColor(column.group);
    final selected = sort.column == column;
    final title = grid.title(column);
    void onTap() => onSort(sort.touched(column));
    return Semantics(
      button: true,
      selected: selected,
      label: l10n.msSortBy(
        '${CompareGrid.groupTitle(column.group, l10n)} $title',
      ),
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: AppColors.finCollectNextWash,
        child: InkWell(
          onTap: onTap,
          child: Container(
            width: width(column),
            height: height,
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: color, width: 3)),
            ),
            padding: const EdgeInsets.fromLTRB(8, 3, 4, 9),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isFirst
                      ? CompareGrid.groupTitle(column.group, l10n).toUpperCase()
                      : '',
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.visible,
                  style: AppTextStyles.badge.copyWith(
                    letterSpacing: 0.6,
                    height: 1.2,
                    color: color,
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _note(
                          AppColors.finCollectNextInk,
                        ).copyWith(fontSize: 12.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 3),
                    Icon(
                      !selected
                          ? Icons.unfold_more_rounded
                          : sort.ascending
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      size: 13,
                      color: selected
                          ? AppColors.bleuArdoise
                          : AppColors.finCollectIdleInk,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CompareTotalRow extends StatelessWidget {
  final CompareGrid grid;
  final List<CompareColumn> columns;
  final double height;
  final double Function(CompareColumn column) width;

  const CompareTotalRow({
    super.key,
    required this.grid,
    required this.columns,
    required this.height,
    required this.width,
  });

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final column in columns)
        Container(
          width: width(column),
          height: height,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: _line, bottom: _line, right: _line),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              grid.total(column),
              style: _value(AppColors.bleuProfond),
            ),
          ),
        ),
    ],
  );
}

class CompareSchoolRow extends StatelessWidget {
  final SchoolLook look;
  final CompareGrid grid;
  final SchoolFigures school;
  final List<CompareColumn> columns;
  final double height;
  final double Function(CompareColumn column) width;
  final void Function(String schoolId, String landing)? onOpen;

  const CompareSchoolRow({
    super.key,
    required this.look,
    required this.grid,
    required this.school,
    required this.columns,
    required this.height,
    required this.width,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(border: Border(bottom: _line)),
    child: Row(
      children: [
        for (final column in columns)
          SizedBox(
            width: width(column),
            height: height,
            child: _CellView(
              cell: grid.cell(column, school),
              semantics: '${look.label}, ${grid.title(column)}',
              onOpen: onOpen == null
                  ? null
                  : (landing) => onOpen!(school.id, landing),
            ),
          ),
      ],
    ),
  );
}

/// Une case. Au survol elle monte un peu et sa couleur se renforce (M2).
class _CellView extends StatefulWidget {
  final CompareCell cell;
  final String semantics;
  final ValueChanged<String>? onOpen;

  const _CellView({
    required this.cell,
    required this.semantics,
    required this.onOpen,
  });

  @override
  State<_CellView> createState() => _CellViewState();
}

class _CellViewState extends State<_CellView> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cell = widget.cell;
    final level = cell.level;
    final tone = SchoolTone.ofLevel(level);
    final link = cell.link;
    final onOpen = widget.onOpen;
    final onTap = link == null || onOpen == null ? null : () => onOpen(link);
    final hot = _hovered && onTap != null;
    final radius = BorderRadius.circular(9);
    return Semantics(
      button: link != null,
      enabled: onTap != null,
      label: [
        widget.semantics,
        cell.value,
        ?cell.note,
        // La couleur ne porte jamais le jugement seule.
        ?switch (level) {
          FigureLevel.good => l10n.msLevelGood,
          FigureLevel.watch => l10n.msLevelWatch,
          FigureLevel.alert => l10n.msLevelAlert,
          null => null,
        },
      ].join(', '),
      excludeSemantics: true,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: AnimatedSlide(
          duration: etDuration(context, AppMotion.fast),
          offset: Offset(0, hot && !etReduceMotion(context) ? -0.04 : 0),
          child: Material(
            color: level == null
                ? (hot ? AppColors.finCollectNextWash : AppColors.surfaceRaised)
                : hot
                ? Color.alphaBlend(tone.fill.withValues(alpha: 0.16), tone.soft)
                : tone.soft,
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: level == null
                  ? BorderSide.none
                  : BorderSide(color: tone.fill.withValues(alpha: 0.35)),
            ),
            child: InkWell(
              borderRadius: radius,
              onTap: onTap,
              onHover: (value) => setState(() => _hovered = value),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(cell.value, style: _value(tone.ink)),
                    ),
                    if (cell.note != null)
                      Text(
                        cell.note!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _note(
                          level == null ? AppColors.textMutedAa : tone.ink,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
