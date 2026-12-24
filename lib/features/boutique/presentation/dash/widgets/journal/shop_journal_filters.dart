import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/debounced_search_field.dart';
import 'package:school_app_flutter/core/components/results/results_filter_chip.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/dash_labels.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dash_window.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_journal.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_family.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/helpers/shop_dash_labels.dart';
import 'package:school_app_flutter/features/boutique/presentation/helpers/boutique_family_style.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Recherche, Devise, Famille (R9), puis ce qu'un clic de la vue d'ensemble a
/// posé et que nul champ ne montre : chaque puce se retire.
class ShopJournalFilters extends StatelessWidget {
  final ShopJournalFilter filter;
  final ShopDashWindow window;

  /// Le nom de l'article choisi, quand la vue d'ensemble le connaît.
  final String? articleLabel;
  final ValueChanged<ShopJournalFilter> onFilter;

  /// La fenêtre du bandeau : retire le jour, ou « Toutes les années ».
  final VoidCallback onPlainWindow;

  const ShopJournalFilters({
    super.key,
    required this.filter,
    required this.window,
    required this.articleLabel,
    required this.onFilter,
    required this.onPlainWindow,
  });

  static const String _all = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final chips = _chips(l10n);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(builder: (context, box) => _fields(l10n, box.maxWidth)),
        if (chips.isNotEmpty || filter.hasCriteria) ...[
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ...chips,
              if (filter.hasCriteria)
                TextButton.icon(
                  onPressed: () => onFilter(filter.cleared()),
                  icon: const Icon(Icons.filter_alt_off_outlined),
                  label: Text(l10n.shopJournalClear),
                ),
            ],
          ),
        ],
      ],
    );
  }

  List<Widget> _chips(AppLocalizations l10n) {
    Widget chip(String label, VoidCallback onClear) => ResultsFilterChip(
      label: label,
      clearLabel: l10n.shopJournalClearChip,
      onClear: onClear,
    );
    return [
      if (window.hasDays)
        chip(ShopDashLabels.days(window.from!, window.to!, l10n), onPlainWindow)
      else if (window.period == ShopPeriod.all)
        chip(l10n.shopJournalChipAll, onPlainWindow),
      if (filter.articleId != null)
        chip(
          articleLabel ?? l10n.shopJournalChipArticle,
          () => onFilter(filter.copyWith(articleId: null)),
        ),
      if (filter.overdue)
        chip(
          l10n.shopJournalChipOverdue,
          () => onFilter(filter.copyWith(overdue: false)),
        ),
    ];
  }

  Widget _fields(AppLocalizations l10n, double width) {
    final search = DebouncedSearchField(
      label: l10n.finDashSearchLabel,
      hint: l10n.shopJournalSearchHint,
      query: filter.query,
      onChanged: (q) => onFilter(filter.copyWith(query: q)),
    );
    final currency = _select(
      label: l10n.finDashFilterCurrency,
      value: filter.currency,
      items: {
        for (final c in const ['USD', 'CDF']) c: DashLabels.till(c, l10n),
      },
      all: l10n.finDashFilterAll,
      onSelected: (v) => onFilter(filter.copyWith(currency: v)),
    );
    final family = _select(
      label: l10n.shopJournalFamily,
      value: filter.family?.wire,
      items: {
        for (final f in ArticleFamily.values)
          f.wire: BoutiqueFamilyStyle.labelOf(f, l10n),
      },
      all: l10n.finDashFilterAll,
      onSelected: (v) =>
          onFilter(filter.copyWith(family: ArticleFamily.fromWire(v))),
    );
    if (width >= AppBreakpoints.dataTableCardsMax) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: AppSpacing.md,
        children: [
          Expanded(flex: AppDimensions.finDashSearchFlex, child: search),
          Expanded(flex: AppDimensions.finDashFilterFlex, child: currency),
          Expanded(flex: AppDimensions.finDashFilterFlex, child: family),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        search,
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: AppSpacing.md,
          children: [
            Expanded(child: currency),
            Expanded(child: family),
          ],
        ),
      ],
    );
  }

  Widget _select({
    required String label,
    required String? value,
    required Map<String, String> items,
    required String all,
    required ValueChanged<String?> onSelected,
  }) => EteeloSelectInput<String>(
    label: label,
    value: value,
    placeholder: all,
    items: [
      EteeloSelectItem(value: _all, label: all),
      for (final e in items.entries)
        EteeloSelectItem(value: e.key, label: e.value),
    ],
    onChanged: (v) => onSelected(v == null || v == _all ? null : v),
  );
}
