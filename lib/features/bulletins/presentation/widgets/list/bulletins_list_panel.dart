import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/results/results_segmented.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_scelle.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_format.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_rows.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/list/bulletins_selection_bar.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/list/bulletins_table.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que la liste affiche à la place des lignes.
enum BulletinsListPhase { loading, error, ready }

/// « Bulletins de la classe » (spec B12-B15) : dans l'ordre du palmarès,
/// filtres, barre de sélection, lignes.
class BulletinsListPanel extends StatelessWidget {
  final BulletinUnite unite;
  final List<BulletinRow> rows;
  final BulletinsListPhase phase;
  final Widget? error;
  final BulletinsFilter filter;
  final Set<String> selected;
  final int? seuil;
  final ValueChanged<BulletinsFilter> onFilter;
  final ValueChanged<String> onToggle;
  final ValueChanged<Iterable<String>> onToggleAll;
  final ValueChanged<BulletinRow> onOpen;
  final VoidCallback onClearSelection;
  final VoidCallback? onPrintSelection;

  /// `null` : pas le droit, ou rien à remettre dans la sélection.
  final VoidCallback? onDeliver;
  final VoidCallback? onCancelDelivery;
  final bool printing;
  final bool delivering;
  final Object? replayKey;

  const BulletinsListPanel({
    super.key,
    required this.unite,
    required this.rows,
    required this.phase,
    required this.filter,
    required this.selected,
    required this.seuil,
    required this.onFilter,
    required this.onToggle,
    required this.onToggleAll,
    required this.onOpen,
    required this.onClearSelection,
    required this.onPrintSelection,
    required this.onDeliver,
    required this.onCancelDelivery,
    this.error,
    this.printing = false,
    this.delivering = false,
    this.replayKey,
  });

  bool get _scelle => unite.etat == BulletinUniteEtat.scellee;

  List<(BulletinsFilter, String)> _options(AppLocalizations l10n) {
    int n(BulletinsFilter f) => BulletinsRows.filter(rows, f).length;
    return [
      (BulletinsFilter.tous, l10n.bulletinsFilterAll(rows.length)),
      if (_scelle) ...[
        (
          BulletinsFilter.nonRemis,
          l10n.bulletinsFilterPending(n(BulletinsFilter.nonRemis)),
        ),
        (
          BulletinsFilter.remisOuEnvoyes,
          l10n.bulletinsFilterDelivered(n(BulletinsFilter.remisOuEnvoyes)),
        ),
      ] else
        (
          BulletinsFilter.incomplets,
          l10n.bulletinsFilterIncomplete(n(BulletinsFilter.incomplets)),
        ),
    ];
  }

  String _subtitle(AppLocalizations l10n) {
    final classes = rows.where((r) => r.classe).length;
    final order = l10n.bulletinsListOrder(classes, rows.length - classes);
    return _scelle ? order : '$order · ${l10n.bulletinsListProvisional}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final options = _options(l10n);
    // Un filtre qui n'a plus de sens pour la case (scellée ↔ provisoire)
    // retombe sur « Tous ».
    final active = options.any((o) => o.$1 == filter)
        ? filter
        : BulletinsFilter.tous;
    final shown = BulletinsRows.filter(rows, active);
    return LayoutBuilder(
      builder: (context, constraints) =>
          _panel(context, l10n, options, active, shown, constraints.maxWidth),
    );
  }

  Widget _panel(
    BuildContext context,
    AppLocalizations l10n,
    List<(BulletinsFilter, String)> options,
    BulletinsFilter active,
    List<BulletinRow> shown,
    double width,
  ) {
    final filters = phase == BulletinsListPhase.ready && rows.isNotEmpty
        ? ResultsSegmented<BulletinsFilter>(
            value: active,
            options: options,
            onChanged: onFilter,
            // Au téléphone, deux lignes plutôt qu'un libellé coupé.
            labelMaxLines: width < AppBreakpoints.classResultsCardsMax ? 2 : 1,
          )
        : null;
    // Les filtres à droite du titre au poste (spec B15) ; dessous ailleurs,
    // où le titre et les trois choix ne tiennent pas sur une ligne.
    final beside = width >= AppBreakpoints.classResultsFullMin;
    return ResultsPanel(
      icon: Icons.assignment_outlined,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.bleuArdoiseSoft,
      title: l10n.bulletinsListTitle(BulletinsFormat.unite(l10n, unite)),
      subtitle: phase == BulletinsListPhase.ready && rows.isNotEmpty
          ? _subtitle(l10n)
          : null,
      action: beside ? filters : null,
      child: switch (phase) {
        BulletinsListPhase.loading => const EteeloListSkeleton(
          rowCount: AppDimensions.bulletinsSkeletonRows,
        ),
        BulletinsListPhase.error => error ?? const SizedBox.shrink(),
        BulletinsListPhase.ready when rows.isEmpty => EteeloEmptyResult(
          medallionIcon: Icons.groups_outlined,
          label: l10n.bulletinsEmptyClassTitle,
          description: l10n.bulletinsEmptyClassBody,
          fullWidthCard: true,
        ),
        BulletinsListPhase.ready => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!beside && filters != null) ...[
              Align(alignment: Alignment.centerLeft, child: filters),
              const SizedBox(height: AppDimensions.spacingM),
            ],
            BulletinsSelectionBar(
              // Les cochées encore dans la liste (une relecture a pu en
              // retirer).
              count: rows.where((r) => selected.contains(r.key)).length,
              onPrint: onPrintSelection,
              onDeliver: onDeliver,
              onCancelDelivery: onCancelDelivery,
              onClear: onClearSelection,
              printing: printing,
              delivering: delivering,
            ),
            if (shown.isEmpty)
              EteeloEmptyResult(
                medallionIcon: Icons.filter_alt_outlined,
                label: l10n.bulletinsFilterEmpty,
                fullWidthCard: true,
                minHeight: 0,
              )
            else
              BulletinsTable(
                rows: shown,
                selected: selected,
                seuil: seuil,
                percentLabel: BulletinsFormat.code(l10n, unite),
                onToggle: onToggle,
                onToggleAll: () => onToggleAll(shown.map((r) => r.key)),
                onOpen: onOpen,
                replayKey: (replayKey, active),
              ),
          ],
        ),
      },
    );
  }

  /// Les bulletins scellés de la sélection.
  static List<BulletinScelle> selectedBulletins(
    List<BulletinRow> rows,
    Set<String> selected,
  ) => [
    for (final r in rows)
      if (selected.contains(r.key) && r.bulletin != null) r.bulletin!,
  ];
}
