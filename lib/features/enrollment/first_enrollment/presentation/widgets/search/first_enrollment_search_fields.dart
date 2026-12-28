import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/buttons/primary_button.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group_bundle.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_view_data.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_look.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/forms/wizard_fields_grid.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les saisies de la recherche que la carte tient (R7 : les noms ne partent
/// qu'à « Rechercher » ou Entrée).
class FeSearchControllers {
  final lastName = TextEditingController();
  final surname = TextEditingController();
  final firstName = TextEditingController();
  final matricule = TextEditingController();
  final lastNameFocus = FocusNode();

  /// Ctrl+F (PageAction.find) : la carte se déplie si elle est repliée,
  /// puis le Nom prend le focus — un champ hors de l'arbre ne le prend pas.
  final findRequests = ValueNotifier<int>(0);

  void find() => findRequests.value++;

  /// Remet les saisies d'accord avec [q]. Avec [from], seuls les champs que
  /// la question a changés : un nom tapé mais pas encore lancé survit au
  /// choix d'un niveau, d'une liste, d'un tri ou d'une page.
  void sync(FirstEnrollmentQuery q, {FirstEnrollmentQuery? from}) {
    void set(TextEditingController c, String v, String? was) {
      if (was != null && was == v) return;
      if (c.text != v) c.text = v;
    }

    set(lastName, q.lastName, from?.lastName);
    set(surname, q.surname, from?.surname);
    set(firstName, q.firstName, from?.firstName);
    set(matricule, q.matricule, from?.matricule);
  }

  void dispose() {
    findRequests.dispose();
    lastName.dispose();
    surname.dispose();
    firstName.dispose();
    matricule.dispose();
    lastNameFocus.dispose();
  }
}

/// Ligne 1 : Cycle · Niveau · Dossier. Ligne 2 : Nom · Post-nom · Prénom ·
/// « Rechercher ». La grille suit le socle (Q6) : 1, 2 puis 3 colonnes.
class FirstEnrollmentSearchFields extends StatelessWidget {
  final FirstEnrollmentQuery query;
  final List<SchoolLevelGroupBundle> groups;
  final FirstEnrollmentCounts? counts;
  final FeSearchControllers controllers;
  final ValueChanged<FirstEnrollmentQuery> onQuery;
  final VoidCallback onSubmit;

  const FirstEnrollmentSearchFields({
    super.key,
    required this.query,
    required this.groups,
    required this.counts,
    required this.controllers,
    required this.onQuery,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = controllers;
    Widget name(
      TextEditingController ctl,
      String label,
      String example, {
      FocusNode? focus,
    }) => EteeloTextInput(
      controller: ctl,
      label: label,
      placeholder: example,
      focusNode: focus,
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => onSubmit(),
    );
    PrimaryButton search({required bool full}) => PrimaryButton(
      label: l10n.feSearchAction,
      icon: Icons.search,
      onPressed: onSubmit,
      fullWidth: full,
    );
    return LayoutBuilder(
      builder: (context, box) {
        final inline = box.maxWidth >= AppBreakpoints.formGridThreeColMin;
        final names = [
          name(
            c.lastName,
            l10n.feLastName,
            l10n.asstPlaceholderLastName,
            focus: c.lastNameFocus,
          ),
          name(c.surname, l10n.feSurname, l10n.asstPlaceholderSurname),
          name(c.firstName, l10n.feFirstName, l10n.asstPlaceholderFirstName),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            WizardFieldsGrid(
              fields: [
                WizardGridField(_cycle(l10n)),
                WizardGridField(_level(l10n)),
                WizardGridField(_dossier(l10n)),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            if (inline)
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final f in names) ...[
                    Expanded(child: f),
                    const SizedBox(width: AppSpacing.md),
                  ],
                  search(full: false),
                ],
              )
            else
              WizardFieldsGrid(
                fields: [
                  for (final f in names) WizardGridField(f),
                  WizardGridField(search(full: true), fullWidth: true),
                ],
              ),
          ],
        );
      },
    );
  }

  /// « Tous » : le sélecteur prend `null` pour « rien de choisi » ; il porte
  /// donc une valeur à lui, rendue `null` à la requête.
  static const _all = '';

  static String? _orNull(String? id) => id == _all ? null : id;

  Widget _cycle(AppLocalizations l10n) => EteeloSelectInput<String>(
    label: l10n.feCycle,
    value: query.cycleId ?? _all,
    searchable: false,
    items: [
      EteeloSelectItem(value: _all, label: l10n.feAllCycles),
      for (final g in groups)
        EteeloSelectItem(value: g.group.id, label: g.group.name),
    ],
    // Un autre cycle vide le niveau s'il n'en fait pas partie (R6).
    onChanged: (picked) {
      final id = _orNull(picked);
      final keep =
          id != null &&
          groups
              .where((g) => g.group.id == id)
              .expand((g) => g.levels)
              .any((l) => l.id == query.levelId);
      onQuery(
        query.copyWith(cycleId: id, levelId: keep ? query.levelId : null),
      );
    },
  );

  Widget _level(AppLocalizations l10n) {
    final shown = query.cycleId == null
        ? groups
        : groups.where((g) => g.group.id == query.cycleId);
    return EteeloSelectInput<String>(
      label: l10n.feLevel,
      value: query.levelId ?? _all,
      items: [
        EteeloSelectItem(value: _all, label: l10n.feAllLevels),
        for (final g in shown)
          for (final level in g.levels)
            EteeloSelectItem(
              value: level.id,
              label: level.name,
              subtitle: query.cycleId == null ? g.group.name : null,
            ),
      ],
      // Choisir un niveau fixe son cycle (R6).
      onChanged: (picked) {
        final id = _orNull(picked);
        onQuery(
          query.copyWith(
            levelId: id,
            cycleId: id == null
                ? query.cycleId
                : groups
                      .firstWhere((g) => g.levels.any((l) => l.id == id))
                      .group
                      .id,
          ),
        );
      },
    );
  }

  /// La liste et le champ Dossier sont le même filtre (R5).
  Widget _dossier(AppLocalizations l10n) {
    final counts = this.counts;
    return EteeloSelectInput<FirstEnrollmentList>(
      label: l10n.feDossier,
      value: query.list,
      searchable: false,
      items: [
        for (final list in FirstEnrollmentList.values)
          EteeloSelectItem(
            value: list,
            label: counts == null
                ? FirstEnrollmentListLook.dossierLabel(list, l10n)
                : l10n.feListWithCount(
                    FirstEnrollmentListLook.dossierLabel(list, l10n),
                    '${counts.of(list)}',
                  ),
          ),
      ],
      onChanged: (list) {
        if (list != null) onQuery(query.copyWith(list: list, missing: null));
      },
    );
  }
}
