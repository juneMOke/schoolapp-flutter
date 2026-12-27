import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_table_footer.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/my_schools_dimensions.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_look.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/schools_list_query.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/list/schools_filters.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/list/schools_table.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/schools_grid.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'onglet Écoles : les filtres s'ils servent, puis des cartes ou une liste,
/// par pages de 25.
class SchoolsBrowser extends StatelessWidget {
  final SchoolsListing listing;
  final Map<String, SchoolLook> looks;
  final DateTime asOf;
  final String? enteringId;
  final ValueChanged<SchoolsListQuery> onQuery;
  final ValueChanged<String> onSheet;
  final ValueChanged<String>? onEnter;
  final Widget Function(SchoolLook look, bool fill) card;

  const SchoolsBrowser({
    super.key,
    required this.listing,
    required this.looks,
    required this.asOf,
    required this.enteringId,
    required this.onQuery,
    required this.onSheet,
    required this.onEnter,
    required this.card,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final query = listing.query;
    final all = listing.all;
    const size = SchoolsListQuery.pageSize;
    final pages = math.max(1, (all.length / size).ceil());
    // Une page de l'adresse qui n'existe plus : la dernière.
    final page = query.page.clamp(1, pages);
    final shown = [
      for (final school in all.skip((page - 1) * size).take(size))
        looks[school.id]!,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (listing.hasFilters) ...[
          SchoolsFilters(listing: listing, onQuery: onQuery),
          const SizedBox(height: MySchoolsDimensions.cardGap),
        ],
        if (shown.isEmpty)
          EteeloEmptyResult(
            label: l10n.msNoMatchTitle,
            description: l10n.msNoMatchBody,
            fullWidthCard: true,
            primaryAction: FilledButton.icon(
              onPressed: () => onQuery(query.cleared),
              icon: const Icon(Icons.close_rounded),
              label: Text(l10n.msClearFilters),
            ),
          )
        else if (listing.layout == SchoolsLayout.cards)
          SchoolsGrid(
            count: shown.length,
            itemBuilder: (index, fill) => card(shown[index], fill),
          )
        else
          SchoolsTable(
            schools: shown,
            dashboard: listing.dashboard,
            asOf: asOf,
            enteringId: enteringId,
            onSheet: onSheet,
            onEnter: onEnter,
          ),
        if (pages > 1) ...[
          const SizedBox(height: AppSpacing.md),
          EteeloTableFooter(
            range: l10n.msRange(
              '${(page - 1) * size + 1}',
              '${(page - 1) * size + shown.length}',
              '${all.length}',
            ),
            currentPage: page,
            totalPages: pages,
            onPageSelected: (p) => onQuery(query.copyWith(page: p)),
          ),
        ],
      ],
    );
  }
}
