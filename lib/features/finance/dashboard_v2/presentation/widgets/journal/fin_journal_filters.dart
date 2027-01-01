import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/debounced_search_field.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_page.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_labels.dart';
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
    final search = DebouncedSearchField(
      label: l10n.finDashSearchLabel,
      hint: l10n.finDashSearchHint,
      query: filter.query,
      onChanged: (q) => onChanged(filter.copyWith(query: q)),
    );
    final currency = _select(
      label: l10n.finDashFilterCurrency,
      value: filter.currency ?? _all,
      items: [
        EteeloSelectItem(value: _all, label: l10n.finDashFilterAll),
        for (final c in const ['USD', 'CDF'])
          EteeloSelectItem(value: c, label: FinDashLabels.till(c, l10n)),
      ],
      onSelected: (v) => onChanged(filter.copyWith(currency: v)),
    );
    final room = _select(
      label: l10n.finDashFilterClassroom,
      value: classroom ?? _all,
      items: [
        EteeloSelectItem(value: _all, label: l10n.finDashFilterAll),
        for (final c in classrooms)
          EteeloSelectItem(value: c.value, label: c.label),
        if (classroom != null &&
            classroom != FinJournalFilter.unassignedClassroom &&
            !classrooms.any((c) => c.value == classroom))
          EteeloSelectItem(value: classroom, label: l10n.finDashUnknownValue),
        EteeloSelectItem(
          value: FinJournalFilter.unassignedClassroom,
          label: l10n.finDashUnassigned,
        ),
      ],
      onSelected: (v) => onChanged(filter.copyWith(classroomId: v)),
    );
    final fee = _select(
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
    );
    const gap = SizedBox(width: AppSpacing.md, height: AppSpacing.sm);
    // Une ligne pleine dès 760 (maquette 14) : la recherche plus large, puis
    // Devise, Classe et Rubrique jusqu'au bord. Dessous (maquette 22) : la
    // recherche, Devise et Classe côte à côte, Rubrique.
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= AppBreakpoints.detailCompactMax) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(flex: AppDimensions.finDashSearchFlex, child: search),
              for (final field in [currency, room, fee]) ...[
                gap,
                Expanded(flex: AppDimensions.finDashFilterFlex, child: field),
              ],
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            search,
            gap,
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: currency),
                gap,
                Expanded(child: room),
              ],
            ),
            gap,
            fee,
          ],
        );
      },
    );
  }

  Widget _select({
    required String label,
    required String value,
    required List<EteeloSelectItem<String>> items,
    required ValueChanged<String?> onSelected,
  }) => EteeloSelectInput<String>(
    label: label,
    // Sans filtre, « Toutes » s'écrit en gris, comme une invite.
    value: value == _all ? null : value,
    placeholder: items.first.label,
    items: items,
    onChanged: (v) => onSelected(v == null || v == _all ? null : v),
  );
}
