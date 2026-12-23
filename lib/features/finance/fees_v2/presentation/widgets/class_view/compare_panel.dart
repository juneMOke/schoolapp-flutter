import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group_bundle.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_schedule_data.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/rules/fee_schedule_rules.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_text.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_tone.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_type.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/fin_fees_panel.dart';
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
    final head = AppTypography.labelMedium.copyWith(
      color: AppColors.insOcre,
      fontWeight: FontWeight.w700,
    );
    Widget cell(String text, {TextStyle? style, bool right = true}) => Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.finFeesMarkerGap,
      ),
      child: Text(
        text,
        textAlign: right ? TextAlign.right : TextAlign.left,
        style: style ?? _body,
      ),
    );
    TableRow row(List<Widget> cells, {bool total = false}) => TableRow(
      decoration: total
          ? null
          : const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.finBillLine)),
            ),
      children: [
        for (final (i, c) in cells.indexed)
          _Cell(
            tint: i != current + 1
                ? null
                : total
                ? AppDimensions.finFeesCompareTotalTint
                : AppDimensions.finFeesCompareTint,
            // Toute la colonne d'une classe l'affiche ; l'en-tête le dit aux
            // lecteurs d'écran.
            onTap: i == 0 || i == current + 1
                ? null
                : () => onLevel(levels[i - 1].id),
            child: c,
          ),
      ],
    );
    Table table({required bool folded}) => Table(
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      // Sans part imposée, la place en trop se répartit entre les colonnes ;
      // [folded] : les classes se partagent la largeur, le total se replie.
      defaultColumnWidth: folded
          ? const FlexColumnWidth()
          : const IntrinsicColumnWidth(),
      columnWidths: folded
          ? const {0: FlexColumnWidth(AppDimensions.finFeesFirstColumnShare)}
          : null,
      children: [
        TableRow(
          decoration: const BoxDecoration(
            color: AppColors.finFeesTableHead,
            border: Border(
              bottom: BorderSide(color: AppColors.finFeesTotalBorder),
            ),
          ),
          children: [
            cell(l10n.finFeesCompareFee, style: head, right: false),
            for (final (i, l) in levels.indexed)
              _LevelHead(
                name: l.name,
                current: i == current,
                style: head,
                onTap: () => onLevel(l.id),
              ),
          ],
        ),
        for (final item in items)
          row([
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.finFeesMarkerGap,
              ),
              child: Row(
                children: [
                  Container(
                    width: AppDimensions.finFeesFeeDot,
                    height: AppDimensions.finFeesFeeDot,
                    decoration: BoxDecoration(
                      color: FinFeesTone.ofFee(data, item.id),
                      borderRadius: const BorderRadius.all(
                        Radius.circular(AppDimensions.finFeesFeeDotRadius),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(child: Text(item.name, style: _body)),
                ],
              ),
            ),
            for (final (i, l) in levels.indexed)
              cell(
                style: i == current ? FinFeesType.amount : null,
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
            style: FinFeesType.amount,
            right: false,
          ),
          for (final l in levels)
            cell(FinFeesText.bag(_total(l.id)), style: FinFeesType.amount),
        ], total: true),
      ],
    );
    return FinFeesPanel(
      icon: Icons.grid_view_outlined,
      title: l10n.finFeesCompareTitle(cycle.group.name),
      subtitle: l10n.finFeesCompareSubtitle,
      child: LayoutBuilder(
        builder: (context, c) {
          final columns = levels.length + AppDimensions.finFeesFirstColumnShare;
          final unit = c.maxWidth / MediaQuery.textScalerOf(context).scale(1);
          if (unit < columns * AppDimensions.finFeesCompareColumn &&
              unit >= columns * AppDimensions.finFeesCompareColumnMin) {
            return table(folded: true);
          }
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: c.maxWidth),
              child: table(folded: false),
            ),
          );
        },
      ),
    );
  }

  static final _body = FinFeesType.amount.copyWith(fontWeight: FontWeight.w400);

  MoneyBag _total(String levelId) =>
      FeeScheduleRules.total(FeeScheduleRules.classFees(data.items, levelId));
}

/// Une case : 35 de haut, teintée pour la classe affichée.
class _Cell extends StatelessWidget {
  final double? tint;
  final VoidCallback? onTap;
  final Widget child;

  const _Cell({required this.tint, required this.onTap, required this.child});

  @override
  Widget build(BuildContext context) {
    final tint = this.tint;
    return InkWell(
      onTap: onTap,
      excludeFromSemantics: true,
      canRequestFocus: false,
      child: Container(
        constraints: BoxConstraints(
          minHeight: pointerTarget(context, AppDimensions.finFeesCompareRow),
        ),
        alignment: AlignmentDirectional.center,
        color: tint == null
            ? null
            : AppColors.bleuArdoise.withValues(alpha: tint),
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }
}

/// La tête d'une colonne : bleu ardoise pour la classe affichée.
class _LevelHead extends StatelessWidget {
  final String name;
  final bool current;
  final TextStyle style;
  final VoidCallback onTap;

  const _LevelHead({
    required this.name,
    required this.current,
    required this.style,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: current,
    child: Material(
      color: current
          ? AppColors.bleuArdoise
          : AppColors.surfaceRaised.withValues(alpha: 0),
      child: InkWell(
        onTap: current ? null : onTap,
        child: Container(
          constraints: BoxConstraints(
            minHeight: pointerTarget(context, AppDimensions.finFeesCompareHead),
          ),
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.finFeesMarkerGap,
          ),
          child: Text(
            name,
            textAlign: TextAlign.right,
            style: style.copyWith(
              color: current ? AppColors.kubaBannerOn : AppColors.financeInk,
            ),
          ),
        ),
      ),
    ),
  );
}
