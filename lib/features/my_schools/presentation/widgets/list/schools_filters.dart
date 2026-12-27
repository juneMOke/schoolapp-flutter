import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_segmented.dart';
import 'package:school_app_flutter/core/components/search/eteelo_search_field.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_texts.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_tones.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/schools_list_query.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/count_chip.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/province_select.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Recherche, province, tri, présentation, et les états avec leurs nombres.
class SchoolsFilters extends StatefulWidget {
  final SchoolsListing listing;
  final ValueChanged<SchoolsListQuery> onQuery;

  const SchoolsFilters({
    super.key,
    required this.listing,
    required this.onQuery,
  });

  @override
  State<SchoolsFilters> createState() => _SchoolsFiltersState();
}

class _SchoolsFiltersState extends State<SchoolsFilters> {
  late final _search = TextEditingController(text: widget.listing.query.search);

  @override
  void didUpdateWidget(SchoolsFilters old) {
    super.didUpdateWidget(old);
    // « Effacer les filtres », ou un retour d'adresse.
    final search = widget.listing.query.search;
    if (search != _search.text) _search.text = search;
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final listing = widget.listing;
    final query = listing.query;
    final search = EteeloSearchField(
      controller: _search,
      hint: l10n.msSearchHint,
      clearLabel: l10n.msClearSearch,
      radius: AppRadius.brSm,
      height: 48,
      onChanged: (text) => widget.onQuery(query.copyWith(search: text)),
    );
    final province = ProvinceSelect(
      provinces: listing.provinces,
      value: query.province,
      onChanged: (value) =>
          widget.onQuery(query.copyWith(province: () => value)),
    );
    final order = LabelledField(
      label: l10n.msSort,
      child: EteeloSelectInput<SchoolsOrder>(
        label: l10n.msSort,
        hideLabel: true,
        value: listing.order,
        minWidth: 0,
        items: [
          for (final o in listing.orders)
            EteeloSelectItem(
              value: o,
              label: switch (o) {
                SchoolsOrder.lastOpened => l10n.msLastOpened,
                SchoolsOrder.todo => l10n.msColTodo,
                SchoolsOrder.name => l10n.msSortName,
                SchoolsOrder.headcount => l10n.msSortHeadcount,
                SchoolsOrder.idle => l10n.msSortIdle,
              },
            ),
        ],
        onChanged: (value) => widget.onQuery(query.copyWith(order: value)),
      ),
    );
    final layout = ResultsSegmented<SchoolsLayout>(
      value: listing.layout,
      options: [
        (SchoolsLayout.cards, l10n.msLayoutCards),
        (SchoolsLayout.list, l10n.msLayoutList),
      ],
      onChanged: (value) => widget.onQuery(query.copyWith(layout: value)),
    );
    final states = listing.states;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 960) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: AppSpacing.md,
                children: [
                  Expanded(flex: 4, child: search),
                  Expanded(flex: 3, child: province),
                  Expanded(flex: 3, child: order),
                  layout,
                ],
              );
            }
            // Le texte agrandi ne laisse pas deux listes côte à côte.
            final narrow =
                constraints.maxWidth <
                (MediaQuery.textScalerOf(context).scale(1) > 1.1 ? 480 : 300);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: [
                search,
                if (narrow) ...[
                  province,
                  order,
                ] else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    spacing: AppSpacing.md,
                    children: [
                      Expanded(child: province),
                      Expanded(child: order),
                    ],
                  ),
                Align(alignment: Alignment.centerLeft, child: layout),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.tight,
          runSpacing: AppSpacing.tight,
          children: [
            CountChip(
              label: l10n.msStateAll,
              count: listing.found,
              selected: query.state == null,
              onTap: () => widget.onQuery(query.copyWith(state: () => null)),
            ),
            for (final state in const [
              SchoolState.active,
              SchoolState.watch,
              SchoolState.stopped,
            ])
              if ((states[state] ?? 0) > 0 || query.state == state)
                CountChip(
                  label: SchoolTexts.state(state, l10n),
                  count: states[state] ?? 0,
                  dot: SchoolTone.ofState(state).fill,
                  selected: query.state == state,
                  onTap: () =>
                      widget.onQuery(query.copyWith(state: () => state)),
                ),
          ],
        ),
      ],
    );
  }
}
