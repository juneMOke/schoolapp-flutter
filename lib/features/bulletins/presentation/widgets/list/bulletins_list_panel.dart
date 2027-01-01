import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/results/results_segmented.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_view_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_format.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_rows.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/list/bulletins_columns.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/list/bulletins_line.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Bulletins de la classe » (R11, R12) : dans l'ordre du palmarès, ses
/// filtres, la sélection et les lignes.
class BulletinsListPanel extends StatelessWidget {
  final BulletinUnite unite;
  final List<BulletinRow> rows;
  final int? seuil;
  final BulletinsViewState view;
  final ValueChanged<BulletinsFilter> onFilter;
  final ValueChanged<String> onToggle;
  final ValueChanged<Iterable<String>> onToggleAll;
  final ValueChanged<BulletinRow> onOpen;
  final Widget selectionBar;

  const BulletinsListPanel({
    super.key,
    required this.unite,
    required this.rows,
    required this.seuil,
    required this.view,
    required this.onFilter,
    required this.onToggle,
    required this.onToggleAll,
    required this.onOpen,
    required this.selectionBar,
  });

  bool get _sealed => unite.etat == BulletinUniteEtat.scellee;

  List<(BulletinsFilter, String)> _options(AppLocalizations l10n) {
    int n(BulletinsFilter f) => BulletinsRows.filter(rows, f).length;
    return [
      (BulletinsFilter.tous, l10n.bulletinsFilterAll(rows.length)),
      if (_sealed) ...[
        (
          BulletinsFilter.nonRemis,
          l10n.bulletinsFilterPending(n(BulletinsFilter.nonRemis)),
        ),
        (
          BulletinsFilter.remis,
          l10n.bulletinsFilterDelivered(n(BulletinsFilter.remis)),
        ),
      ] else if (rows.every((r) => r.verifie))
        (
          BulletinsFilter.incomplets,
          l10n.bulletinsFilterIncomplete(n(BulletinsFilter.incomplets)),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final options = _options(l10n);
    // Un filtre qui n'a plus de sens (scellée ↔ provisoire) retombe sur Tous.
    final active = options.any((o) => o.$1 == view.filter)
        ? view.filter
        : BulletinsFilter.tous;
    final shown = BulletinsRows.filter(rows, active);
    final ranked = rows.where((r) => r.classe).length;
    final order = l10n.bulletinsListOrder(ranked, rows.length - ranked);
    return ResultsBoardCard(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scale = MediaQuery.textScalerOf(context).scale(1);
          final width = constraints.maxWidth / scale;
          final cards = width < AppBreakpoints.bulletinsTableMin;
          final compact = width < AppBreakpoints.dialogCompactMax;
          final filters = ResultsSegmented<BulletinsFilter>(
            value: active,
            options: options,
            onChanged: onFilter,
            slim: !compact,
            proportional: true,
            expand: compact,
            labelMaxLines: compact ? 2 : 1,
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ResultsBoardHead(
                icon: Icons.assignment_outlined,
                ink: AppColors.bleuArdoise,
                soft: AppColors.rdEye,
                line: AppColors.rdOpenBorder,
                title: l10n.bulletinsListTitle(
                  BulletinsFormat.unite(l10n, unite),
                ),
                subtitle: _sealed
                    ? order
                    : '$order · ${l10n.bulletinsListProvisional}',
                action: compact ? null : filters,
                below: compact ? filters : null,
              ),
              selectionBar,
              if (shown.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.xxl),
                  child: Text(
                    l10n.bulletinsFilterEmpty,
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                )
              else if (cards)
                ..._lines(shown, active, card: true, number: true)
              else
                _table(l10n, shown, active, width),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _lines(
    List<BulletinRow> shown,
    BulletinsFilter active, {
    required bool card,
    required bool number,
  }) => [
    for (final (i, row) in shown.indexed)
      ResultsCascade(
        key: ValueKey(row.key),
        index: i,
        stagger: AppMotion.rowStagger,
        replayKey: (unite.id, active),
        child: BulletinsLine(
          row: row,
          seuil: seuil,
          selected: view.selected.contains(row.key),
          card: card,
          number: number,
          onToggle: () => onToggle(row.key),
          onOpen: () => onOpen(row),
        ),
      ),
  ];

  Widget _table(
    AppLocalizations l10n,
    List<BulletinRow> shown,
    BulletinsFilter active,
    double width,
  ) {
    final number = width >= AppBreakpoints.bulletinsNumberMin;
    final checked = shown.where((r) => view.selected.contains(r.key)).length;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(borderRadius: AppRadius.brMd),
      // Au-dessus des lignes : elles ne mangent pas ses coins.
      foregroundDecoration: BoxDecoration(
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BulletinsHeadLine(
            all: checked == shown.length ? true : (checked > 0 ? null : false),
            number: number,
            sealed: _sealed,
            percentLabel: BulletinsFormat.code(l10n, unite),
            onToggleAll: () => onToggleAll(shown.map((r) => r.key)),
          ),
          ..._lines(shown, active, card: false, number: number),
        ],
      ),
    );
  }
}
