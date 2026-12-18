import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_page.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_labels.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/journal/fin_journal_search.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une option d'un filtre : sa valeur sur le fil, son libellé.
typedef FinFilterOption = ({String value, String label});

/// Recherche, Devise, Classe, Rubrique (R9). Une valeur venue de l'adresse
/// et absente du catalogue reste choisissable : sinon le filtre serait actif
/// sans se voir.
class FinJournalFilters extends StatelessWidget {
  final FinJournalFilter filter;
  final List<FinFilterOption> classrooms;
  final List<FinFilterOption> feeItems;
  final ValueChanged<FinJournalFilter> onChanged;

  const FinJournalFilters({
    super.key,
    required this.filter,
    required this.classrooms,
    required this.feeItems,
    required this.onChanged,
  });

  static const String _all = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final classroom = filter.classroomId;
    final feeItem = filter.feeItemId ?? filter.feeCode;
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.end,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: AppDimensions.finDashSearchMinWidth,
            maxWidth: AppDimensions.finDashSearchMinWidth * 1.5,
          ),
          child: FinJournalSearch(
            query: filter.query,
            onChanged: (q) => onChanged(filter.copyWith(query: q)),
          ),
        ),
        _select(
          label: l10n.finDashFilterCurrency,
          value: filter.currency ?? _all,
          items: [
            EteeloSelectItem(value: _all, label: l10n.finDashFilterAll),
            for (final c in const ['USD', 'CDF'])
              EteeloSelectItem(value: c, label: FinDashLabels.till(c, l10n)),
          ],
          onSelected: (v) => onChanged(filter.copyWith(currency: v)),
        ),
        _select(
          label: l10n.finDashFilterClassroom,
          value: classroom ?? _all,
          items: [
            EteeloSelectItem(value: _all, label: l10n.finDashFilterAll),
            for (final c in classrooms)
              EteeloSelectItem(value: c.value, label: c.label),
            if (classroom != null &&
                classroom != FinJournalFilter.unassignedClassroom &&
                !classrooms.any((c) => c.value == classroom))
              EteeloSelectItem(
                value: classroom,
                label: l10n.finDashUnknownValue,
              ),
            EteeloSelectItem(
              value: FinJournalFilter.unassignedClassroom,
              label: l10n.finDashUnassigned,
            ),
          ],
          onSelected: (v) => onChanged(filter.copyWith(classroomId: v)),
        ),
        _select(
          label: l10n.finDashFilterFeeItem,
          value: feeItem ?? _all,
          items: [
            EteeloSelectItem(value: _all, label: l10n.finDashFilterAll),
            for (final f in feeItems)
              EteeloSelectItem(value: f.value, label: f.label),
            if (feeItem != null && !feeItems.any((f) => f.value == feeItem))
              EteeloSelectItem(value: feeItem, label: feeItem),
          ],
          onSelected: (v) =>
              onChanged(filter.copyWith(feeItemId: v, feeCode: null)),
        ),
      ],
    );
  }

  Widget _select({
    required String label,
    required String value,
    required List<EteeloSelectItem<String>> items,
    required ValueChanged<String?> onSelected,
  }) => ConstrainedBox(
    constraints: const BoxConstraints(
      minWidth: AppDimensions.finDashFilterMinWidth,
      maxWidth: AppDimensions.finDashFilterMinWidth * 1.4,
    ),
    child: EteeloSelectInput<String>(
      label: label,
      value: value,
      items: items,
      onChanged: (v) => onSelected(v == null || v == _all ? null : v),
    ),
  );
}
