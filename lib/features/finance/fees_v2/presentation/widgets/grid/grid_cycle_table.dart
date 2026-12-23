import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group_bundle.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_item.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_schedule_data.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/rules/fee_schedule_rules.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fin_fees_state.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_text.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_tone.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_type.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/class_view/fin_fees_find_target.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/grid/grid_cell.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le tableau d'un cycle : une ligne par classe, une colonne par frais
/// (filet de sa teinte, devise sous le nom), puis « Total de l'année » sur
/// fond sombre. Survol d'une case : sa ligne et sa colonne se teintent (M7).
/// Le tableau défile de côté quand la place manque.
class GridCycleTable extends StatefulWidget {
  final FeeScheduleData data;

  /// La case que l'on vient d'enregistrer (M6).
  final FinFeesHighlight? highlight;
  final SchoolLevelGroupBundle cycle;
  final List<FeeItem> items;
  final Color tone;
  final ValueChanged<String> onLevel;

  /// Toucher une case : modifier le frais pour la classe, ou l'y ajouter.
  /// `null` : lecture seule (ou hors ligne).
  final void Function(FeeItem item, String levelId)? onCell;

  const GridCycleTable({
    super.key,
    required this.data,
    this.highlight,
    required this.cycle,
    required this.items,
    required this.tone,
    required this.onLevel,
    required this.onCell,
  });

  @override
  State<GridCycleTable> createState() => _GridCycleTableState();
}

class _GridCycleTableState extends State<GridCycleTable> {
  (int, int)? _hover;

  void _setHover((int, int)? v) {
    if (_hover != v) setState(() => _hover = v);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final wash = widget.tone.withValues(
      alpha: AppDimensions.finFeesCycleWashAlpha,
    );
    final head = AppTypography.labelMedium.copyWith(
      color: AppColors.financeInk,
      fontWeight: FontWeight.w700,
    );
    final levels = widget.cycle.levels;
    final onCell = widget.onCell;
    final table = Table(
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      defaultColumnWidth: const IntrinsicColumnWidth(),
      children: [
        TableRow(
          decoration: const BoxDecoration(color: AppColors.finFeesTableHead),
          children: [
            _pad(
              Text(
                l10n.finFeesGridClass,
                style: head.copyWith(color: AppColors.insOcre),
              ),
            ),
            for (final (c, item) in widget.items.indexed)
              Container(
                decoration: BoxDecoration(
                  color: _hover?.$2 == c ? wash : null,
                  border: Border(
                    top: BorderSide(
                      color: FinFeesTone.ofFee(widget.data, item.id),
                      width: AppDimensions.finFeesCardFilet,
                    ),
                  ),
                ),
                child: _pad(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(item.name, textAlign: TextAlign.right, style: head),
                      Text(
                        l10n.finFeesGridInCurrency(
                          FinFeesText.currencyWord(item.currency, l10n),
                        ),
                        style: AppTypography.labelSmall.copyWith(
                          color: FinFeesTone.ofCurrency(item.currency).$2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            _fill(
              AppColors.bleuProfond,
              Text(
                l10n.finFeesYearTotal,
                textAlign: TextAlign.right,
                style: head.copyWith(color: AppColors.kubaBannerOn),
              ),
            ),
          ],
        ),
        for (final (r, level) in levels.indexed)
          TableRow(
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.finBillLine)),
            ),
            children: [
              _LevelName(
                name: level.name,
                washed: _hover?.$1 == r,
                wash: wash,
                onTap: () => widget.onLevel(level.id),
              ),
              for (final (c, item) in widget.items.indexed)
                FinFeesFindTarget(
                  haloId: switch (widget.highlight) {
                    final h?
                        when h.feeItemId == item.id && h.levelId == level.id =>
                      h.seq,
                    _ => null,
                  },
                  borderRadius: AppRadius.brSm,
                  child: GridCell(
                    item: item,
                    levelId: level.id,
                    levelName: level.name,
                    washed:
                        _hover != null && (_hover!.$1 == r || _hover!.$2 == c),
                    hovered: _hover == (r, c),
                    wash: wash,
                    onHover: (v) => _setHover(v ? (r, c) : null),
                    onTap: onCell == null ? null : () => onCell(item, level.id),
                  ),
                ),
              _fill(
                r.isOdd
                    ? AppColors.finFeesTotalAlt
                    : AppColors.finFeesTableHead,
                Text(
                  FinFeesText.bag(
                    FeeScheduleRules.total(
                      FeeScheduleRules.classFees(widget.items, level.id),
                    ),
                  ),
                  textAlign: TextAlign.right,
                  style: FinFeesType.amount,
                ),
              ),
            ],
          ),
      ],
    );
    return LayoutBuilder(
      builder: (context, c) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: c.maxWidth),
          child: table,
        ),
      ),
    );
  }

  static Widget _pad(Widget child) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.sm,
    ),
    child: child,
  );

  /// La colonne du total : sa couleur sur toute la hauteur de la ligne.
  static Widget _fill(Color color, Widget child) => TableCell(
    verticalAlignment: TableCellVerticalAlignment.fill,
    child: Container(
      color: color,
      alignment: AlignmentDirectional.centerEnd,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: child,
    ),
  );
}

class _LevelName extends StatelessWidget {
  final String name;
  final bool washed;
  final Color wash;
  final VoidCallback onTap;

  const _LevelName({
    required this.name,
    required this.washed,
    required this.wash,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: etDuration(context, AppMotion.fast),
      color: washed ? wash : AppColors.surfaceRaised.withValues(alpha: 0),
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.finFeesGridRowHeight,
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          alignment: AlignmentDirectional.centerStart,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(name, style: FinFeesType.strong),
              const SizedBox(width: AppSpacing.sm),
              const Icon(
                Icons.arrow_forward,
                size: AppDimensions.finFeesMarkerArrow,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
