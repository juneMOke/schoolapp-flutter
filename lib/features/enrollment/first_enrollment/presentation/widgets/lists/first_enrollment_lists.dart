import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/filter_list_nav.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_view_data.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_look.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une liste et, sur « Dossiers à compléter », un motif (R4).
class FeListChoice extends Equatable {
  final FirstEnrollmentList list;
  final DossierGap? missing;

  const FeListChoice(this.list, [this.missing]);

  @override
  List<Object?> get props => [list, missing];
}

/// Bloc C dès 976 de page : la colonne « Listes » (`FilterListNav`). Les
/// compteurs portent sur le périmètre seulement ; `null` pendant le premier
/// chargement.
class FirstEnrollmentListsNav extends StatelessWidget {
  final FirstEnrollmentCounts? counts;
  final FeListChoice selected;
  final ValueChanged<FeListChoice> onChoice;

  const FirstEnrollmentListsNav({
    super.key,
    required this.counts,
    required this.selected,
    required this.onChoice,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final counts = this.counts;
    return FilterListNav<FirstEnrollmentList, DossierGap>(
      title: l10n.feLists,
      selected: selected.list,
      selectedSub: selected.missing,
      onSelected: (list) => onChoice(FeListChoice(list)),
      onSubSelected: (gap) => onChoice(FeListChoice(selected.list, gap)),
      footer: l10n.feListsFooter,
      items: [
        for (final list in FirstEnrollmentList.values)
          _item(list, FirstEnrollmentListLook.of(list, l10n), counts, l10n),
      ],
    );
  }

  FilterListNavItem<FirstEnrollmentList, DossierGap> _item(
    FirstEnrollmentList list,
    FirstEnrollmentListLook look,
    FirstEnrollmentCounts? counts,
    AppLocalizations l10n,
  ) => FilterListNavItem(
    value: list,
    icon: look.icon,
    tone: look.tone,
    toneSoft: look.soft,
    label: look.label,
    count: counts?.of(list),
    subs: list == FirstEnrollmentList.incomplete && counts != null
        ? [
            for (final e in counts.byGap.entries)
              FilterListNavSub(
                value: e.key,
                label: FirstEnrollmentListLook.gapLabel(e.key, l10n),
                count: e.value,
              ),
          ]
        : const [],
  );
}

/// Bloc C sous 976 : le menu « Liste », compteurs et motifs compris.
class FirstEnrollmentListSelect extends StatelessWidget {
  final FirstEnrollmentCounts? counts;
  final FeListChoice selected;
  final ValueChanged<FeListChoice> onChoice;

  const FirstEnrollmentListSelect({
    super.key,
    required this.counts,
    required this.selected,
    required this.onChoice,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final counts = this.counts;
    String withCount(String label, int? n) =>
        n == null ? label : l10n.feListWithCount(label, formatCount(n));
    final items = <EteeloSelectItem<FeListChoice>>[];
    for (final list in FirstEnrollmentList.values) {
      final look = FirstEnrollmentListLook.of(list, l10n);
      items.add(
        EteeloSelectItem(
          value: FeListChoice(list),
          label: withCount(look.label, counts?.of(list)),
          icon: look.icon,
        ),
      );
      if (list == FirstEnrollmentList.incomplete && counts != null) {
        for (final e in counts.byGap.entries) {
          final gap = FirstEnrollmentListLook.gapLabel(e.key, l10n);
          items.add(
            EteeloSelectItem(
              value: FeListChoice(list, e.key),
              label: withCount('${look.label} · $gap', e.value),
            ),
          );
        }
      }
    }
    return EteeloSelectInput<FeListChoice>(
      label: l10n.feList,
      items: items,
      value: selected,
      searchable: false,
      onChanged: (choice) {
        if (choice != null) onChoice(choice);
      },
    );
  }
}
