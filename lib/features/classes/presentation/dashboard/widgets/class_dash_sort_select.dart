import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_table.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

String classDashColumn(ClassDashSort sort, AppLocalizations l10n) =>
    switch (sort) {
      ClassDashSort.name => l10n.clsDashColClass,
      ClassDashSort.load => l10n.clsDashColLoad,
      ClassDashSort.split => l10n.clsDashColSplit,
      ClassDashSort.inactive => l10n.clsDashInactives,
    };

/// Le tri des cartes, qui n'ont pas d'en-tête à toucher.
class ClassDashSortSelect extends StatelessWidget {
  final ClassDashSort sort;
  final bool ascending;

  /// La même colonne redemandée renverse l'ordre.
  final ValueChanged<ClassDashSort> onSort;

  const ClassDashSortSelect({
    super.key,
    required this.sort,
    required this.ascending,
    required this.onSort,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      spacing: AppSpacing.sm,
      children: [
        Expanded(
          child: EteeloSelectInput<ClassDashSort>(
            label: l10n.clsDashSort,
            hideLabel: true,
            density: EteeloSelectDensity.compact,
            searchable: false,
            minWidth: 0,
            value: sort,
            items: [
              for (final s in ClassDashSort.values)
                EteeloSelectItem(
                  value: s,
                  label: l10n.clsDashSortBy(
                    classDashColumn(s, l10n).toLowerCase(),
                  ),
                ),
            ],
            onChanged: (s) {
              if (s != null && s != sort) onSort(s);
            },
          ),
        ),
        IconButton(
          tooltip: l10n.clsDashSortReverse,
          onPressed: () => onSort(sort),
          icon: Icon(
            ascending ? Icons.arrow_upward : Icons.arrow_downward,
            color: AppColors.bleuArdoise,
          ),
        ),
      ],
    );
  }
}
