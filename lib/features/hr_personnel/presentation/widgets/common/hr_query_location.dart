import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/components/controls/collection_view_mode.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_category_key.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_roster_query.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_seniority_band.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/helpers/hr_location_filters.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_file_query.dart';

export 'package:school_app_flutter/features/hr_personnel/presentation/helpers/hr_location_filters.dart';

/// Les filtres d'une liste d'agents tenus dans l'adresse :
/// `?categorie=teacher&anciennete=overTen&dossier=incomplet&tri=oldest`. F5 les retrouve sur le web,
/// Précédent revient aux filtres d'avant.
///
/// La recherche n'y va pas : chaque frappe serait une entrée d'historique.
/// Les valeurs par défaut (toutes catégories, tri par nom, cartes) laissent
/// l'adresse nue.
class HrQueryLocation extends StatelessWidget {
  static const categoryParam = 'categorie';
  static const seniorityParam = 'anciennete';
  static const dossierParam = 'dossier';
  static const dossierIncomplete = 'incomplet';
  static const contractParam = 'contrat';
  static const syncParam = 'synchro';
  static const syncUnsent = 'attente';
  static const pageParam = 'page';
  static const tabParam = 'onglet';
  static const sortParam = 'tri';
  static const viewParam = 'vue';

  final HrRosterQuery query;

  /// `null` : l'écran n'a pas de bascule cartes/liste.
  final CollectionViewMode? viewMode;

  /// Faux sur un écran qui lit le serveur : « non renseignée » n'y est pas un
  /// filtre (il la refuserait), et une adresse qui la porte vaut « toutes ».
  final bool acceptsUnknownCategory;

  /// Faux pour qui ne voit pas les pièces : « dossier incomplet » dans une
  /// adresse n'est pas une question qu'on puisse lui poser.
  final bool acceptsIncomplete;

  /// L'onglet affiché ; `null` : celui par défaut, ou un écran sans onglet.
  final String? tab;

  /// La page affichée, à partir de 0 ; `null` : le Tableau de bord, qui n'a
  /// ni page ni filtres du Fichier dans son adresse.
  final int? page;
  final void Function(HrLocationFilters filters) onLocation;
  final Widget child;

  const HrQueryLocation({
    super.key,
    required this.query,
    this.viewMode,
    this.acceptsUnknownCategory = true,
    this.acceptsIncomplete = true,
    this.tab,
    this.page,
    required this.onLocation,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final view = viewMode;
    final shown = page;
    return LocationParamsSync(
      current: {
        tabParam: tab,
        categoryParam: query.category?.name,
        seniorityParam: query.seniority?.name,
        dossierParam: query.incompleteOnly ? dossierIncomplete : null,
        sortParam: query.sort == HrRosterSort.name ? null : query.sort.name,
        if (view != null)
          viewParam: view == CollectionViewMode.grid ? null : view.name,
        // Le contrat et l'envoi ne filtrent que le Fichier : ailleurs, une
        // adresse qui les porte n'en dit rien.
        if (shown != null) ...{
          contractParam: query.contract?.name,
          syncParam: query.unsentOnly ? syncUnsent : null,
          pageParam: shown == 0 ? null : '${shown + 1}',
        },
      },
      onLocation: (values) => onLocation(
        HrLocationFilters(
          category: switch (_byName(
            HrCategoryKey.values,
            values[categoryParam],
          )) {
            HrCategoryKey.unknown when !acceptsUnknownCategory => null,
            final key => key,
          },
          seniority: _byName(HrSeniorityBand.values, values[seniorityParam]),
          incompleteOnly:
              acceptsIncomplete && values[dossierParam] == dossierIncomplete,
          contract: _byName(StaffContractFilter.values, values[contractParam]),
          unsentOnly: values[syncParam] == syncUnsent,
          tab: values[tabParam],
          page: switch (int.tryParse(values[pageParam] ?? '')) {
            final number? when number > 1 => number - 1,
            _ => 0,
          },
          sort:
              _byName(HrRosterSort.values, values[sortParam]) ??
              HrRosterSort.name,
          viewMode:
              _byName(CollectionViewMode.values, values[viewParam]) ??
              CollectionViewMode.grid,
        ),
      ),
      // Une page rebornée (liste raccourcie) corrige l'adresse sans y laisser
      // d'étape.
      quietKeys: const {pageParam},
      child: child,
    );
  }

  /// Une valeur inconnue (lien tronqué, ancienne version) vaut le défaut.
  static T? _byName<T extends Enum>(List<T> values, String? name) =>
      name == null ? null : values.where((v) => v.name == name).firstOrNull;
}
