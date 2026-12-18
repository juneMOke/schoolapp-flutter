import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group_bundle.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/enrollment_cycle_palette.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_schedule_data.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/rules/fee_schedule_rules.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_text.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_tone.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Comparer les classes · {cycle} » (R9) : le total de chaque frais par
/// classe du cycle, la colonne de la classe affichée surlignée. Toucher une
/// classe l'affiche. Étroit : le tableau défile de côté (maquette 360).
class ComparePanel extends StatelessWidget {
  final FeeScheduleData data;
  final SchoolLevelGroupBundle cycle;
  final String levelId;
  final ValueChanged<String> onLevel;

  const ComparePanel({
    super.key,
    required this.data,
    required this.cycle,
    required this.levelId,
    required this.onLevel,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final levels = cycle.levels;
    final items = [
      for (final i in data.items)
        if (levels.any((l) => i.appliesTo(l.id))) i,
    ];
    final current = levels.indexWhere((l) => l.id == levelId);
    final cycleTone = cycleColorForCode(cycle.group.code);
    final head = AppTypography.labelMedium.copyWith(
      color: AppColors.insOcre,
      fontWeight: FontWeight.w700,
    );
    const body = TextStyle(
      fontFamily: 'Inter',
      fontSize: AppDimensions.finFeesTableText,
      color: AppColors.textPrimary,
      fontFeatures: [FontFeature.tabularFigures()],
    );
    Widget cell(String text, {TextStyle? style, bool right = true}) => Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      child: Text(
        text,
        textAlign: right ? TextAlign.right : TextAlign.left,
        style: style ?? body,
      ),
    );
    TableRow row(List<Widget> cells, {Color? color}) => TableRow(
      decoration: BoxDecoration(
        color: color,
        border: const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      children: [
        for (final (i, c) in cells.indexed)
          i == current + 1
              ? ColoredBox(
                  color: cycleTone.withValues(
                    alpha: AppDimensions.finFeesCycleWashAlpha,
                  ),
                  child: c,
                )
              : c,
      ],
    );
    final table = Table(
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      defaultColumnWidth: const IntrinsicColumnWidth(),
      columnWidths: const {0: IntrinsicColumnWidth(flex: 1)},
      children: [
        TableRow(
          decoration: const BoxDecoration(color: AppColors.finFeesTableHead),
          children: [
            cell(l10n.finFeesCompareFee, style: head, right: false),
            for (final (i, l) in levels.indexed)
              _LevelHead(
                name: l.name,
                current: i == current,
                tone: cycleTone,
                style: head,
                onTap: () => onLevel(l.id),
              ),
          ],
        ),
        for (final item in items)
          row([
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Container(
                    width: AppDimensions.finFeesFeeDot,
                    height: AppDimensions.finFeesFeeDot,
                    decoration: BoxDecoration(
                      color: FinFeesTone.ofFee(data, item.id),
                      borderRadius: AppRadius.brSm,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(child: Text(item.name, style: body)),
                ],
              ),
            ),
            for (final l in levels)
              cell(
                item.appliesTo(l.id)
                    ? FinFeesText.money(
                        ClassFee(item, item.installmentsOf(l.id)).total,
                      )
                    : '—',
              ),
          ]),
        row([
          cell(
            l10n.finFeesCompareTotal,
            style: body.copyWith(fontWeight: FontWeight.w700),
            right: false,
          ),
          for (final l in levels)
            cell(
              FinFeesText.bag(_total(l.id)),
              style: body.copyWith(fontWeight: FontWeight.w700),
            ),
        ]),
      ],
    );
    return ResultsPanel(
      icon: Icons.grid_view_rounded,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.bleuArdoiseSoft,
      title: l10n.finFeesCompareTitle(cycle.group.name),
      subtitle: l10n.finFeesCompareSubtitle,
      child: LayoutBuilder(
        builder: (context, c) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: c.maxWidth),
            child: table,
          ),
        ),
      ),
    );
  }

  MoneyBag _total(String levelId) =>
      FeeScheduleRules.total(FeeScheduleRules.classFees(data.items, levelId));
}

class _LevelHead extends StatelessWidget {
  final String name;
  final bool current;
  final Color tone;
  final TextStyle style;
  final VoidCallback onTap;

  const _LevelHead({
    required this.name,
    required this.current,
    required this.tone,
    required this.style,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: current ? tone : Colors.transparent,
      child: InkWell(
        onTap: current ? null : onTap,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
          ),
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text(
            name,
            textAlign: TextAlign.right,
            style: style.copyWith(
              color: current ? AppColors.kubaBannerOn : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
