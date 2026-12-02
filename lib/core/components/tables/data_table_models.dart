import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/tables/data_table_density.dart';
import 'package:school_app_flutter/core/components/tables/data_table_tone.dart';

/// Type de texte pour une cellule de table.
enum DataTableCellTextVariant { regular, strong, mono }

/// Definition d'une colonne pour un rendu de table uniforme.
class DataTableColumnDef {
  final String label;
  final int flex;
  final bool sortable;
  final int? sortIndex;

  const DataTableColumnDef({
    required this.label,
    this.flex = 1,
    this.sortable = false,
    this.sortIndex,
  });
}

/// Donnees d'une cellule textuelle.
///
/// [secondaryText] : ligne secondaire optionnelle affichee sous le texte
/// principal (ex. date de naissance sous le nom en rendu etroit/telephone).
/// Ignoree si [child] est fourni.
class DataTableCellSpec {
  final String text;
  final Widget? child;
  final DataTableCellTextVariant variant;
  final TextAlign textAlign;
  final String? secondaryText;
  final DataTableCellTextVariant secondaryVariant;

  /// Teinte du texte, quand la valeur elle-même porte un sens (un reste dû, un
  /// montant encaissé). `null` → couleur du variant, comportement historique.
  ///
  /// Passe par le style plutôt que par [child] : une cellule à `child` est
  /// alignée à gauche et mise à l'échelle par un `FittedBox`, ce qui casserait
  /// l'alignement à droite et l'ellipse des colonnes de montant.
  final Color? color;

  /// Teinte de la ligne secondaire. `null` → couleur du variant.
  final Color? secondaryColor;

  /// Explication de la ligne secondaire, au survol et pour l'accessibilité.
  ///
  /// La ligne secondaire est **tronquée à une ligne** : elle porte souvent une
  /// mention dense — une conversion, un reste, un motif — que la colonne ne
  /// peut pas montrer en entier. Une infobulle la rend lisible sans élargir la
  /// table, et l'énonce à qui ne la voit pas.
  ///
  /// `null` → aucune infobulle, comportement historique.
  final String? secondaryTooltip;

  const DataTableCellSpec({
    this.text = '',
    this.child,
    this.variant = DataTableCellTextVariant.regular,
    this.textAlign = TextAlign.start,
    this.secondaryText,
    this.secondaryVariant = DataTableCellTextVariant.regular,
    this.color,
    this.secondaryColor,
    this.secondaryTooltip,
  });
}

/// Identifiant de type pour le rendu trailing.
///
/// Les consommateurs peuvent definir leurs propres types sans modifier le core.
@immutable
class DataTableTrailingType {
  final String key;

  const DataTableTrailingType(this.key);

  static const none = DataTableTrailingType('none');
  static const eye = DataTableTrailingType('eye');
  static const chevronOpen = DataTableTrailingType('chevron_open');
  static const chevronClose = DataTableTrailingType('chevron_close');

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DataTableTrailingType &&
          runtimeType == other.runtimeType &&
          key == other.key;

  @override
  int get hashCode => key.hashCode;
}

/// Specification trailing de ligne.
class DataTableTrailingSpec {
  final DataTableTrailingType type;
  final VoidCallback? onTap;
  final String? tooltip;
  final String? semanticLabel;
  final bool enabled;

  const DataTableTrailingSpec({
    this.type = DataTableTrailingType.none,
    this.onTap,
    this.tooltip,
    this.semanticLabel,
    this.enabled = true,
  });
}

/// Representation data-driven d'une ligne de table.
class DataTableRowSpec {
  final String id;
  final String displayName;
  final Widget? leading;
  final List<DataTableCellSpec> cells;
  final DataTableTrailingSpec trailing;
  final VoidCallback? onTap;

  /// La fiche de cette ligne est ouverte à côté de la liste.
  final bool selected;

  const DataTableRowSpec({
    required this.id,
    required this.displayName,
    required this.cells,
    this.leading,
    this.trailing = const DataTableTrailingSpec(),
    this.onTap,
    this.selected = false,
  });
}

/// Configuration de pagination uniforme pour les tableaux.
///
/// Convention : [currentPage] et [totalPages] sont **1-based**.
/// - Page 1 = première page (première page visible pour l'utilisateur).
/// - Les BLoCs stockent généralement une page 0-based ; les containers
///   doivent faire `summariesPage + 1` avant de passer la valeur ici.
class DataTablePaginationConfig {
  /// Page courante, **1-based** (1 = première page).
  final int currentPage;

  /// Nombre total de pages, **1-based**.
  final int totalPages;
  final int pageSize;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final bool isLoading;
  final String Function(int current, int total)? pageLabel;

  /// Saut direct à une page (**1-based**). Fourni, le pied montre les
  /// numéros de page (`EteeloPageNumbers`) au lieu de « Page 1 / 3 » ;
  /// `null` — le défaut — garde la barre historique.
  final ValueChanged<int>? onPageSelected;

  const DataTablePaginationConfig({
    required this.currentPage,
    required this.totalPages,
    required this.pageSize,
    required this.onPrevious,
    required this.onNext,
    this.isLoading = false,
    this.pageLabel,
    this.onPageSelected,
  });
}

/// Footer standardise de table.
class DataTableFooterConfig {
  final String label;
  final DataTablePaginationConfig? pagination;
  final int? total;
  final String? unit;

  const DataTableFooterConfig({
    required this.label,
    this.pagination,
    this.total,
    this.unit,
  });
}

/// Configuration principale de [DataTableView].
class DataTableViewConfig {
  final List<DataTableColumnDef> columns;
  final bool isLoading;
  final bool isError;
  final String? loadingLabel;
  final String? emptyLabel;
  final String? errorLabel;
  final int? sortColumnIndex;
  final bool sortAscending;
  final OnDataTableSort? onSortChanged;
  final DataTableFooterConfig? footer;
  final DataTableDensity density;
  final String? semanticsLabel;

  /// Habillage teinté de la table, ou `null` — le défaut — pour le rendu
  /// historique : surface blanche, en-tête blanc, aucune zébrure.
  ///
  /// Les couleurs arrivent **déjà calculées** : le socle ne connaît pas les
  /// formules de dérivation d'un écran. Cf. [DataTableTone].
  final DataTableTone? tone;

  /// Largeur sous laquelle en-tête et lignes défilent horizontalement au lieu
  /// d'écraser leurs colonnes (`EteeloMinWidthScroll`) ; la pagination reste
  /// en place. `null` — le défaut — : la table suit la largeur reçue.
  final double? minWidth;

  /// Rendu sous `AppBreakpoints.dataTableCardsMax` (téléphone) : les colonnes
  /// telles quelles, ou une carte par ligne. Opt-in : une table qui a déjà sa
  /// forme étroite (colonnes fusionnées, défilement voulu) la garde.
  final DataTablePhoneLayout phoneLayout;

  /// En cartes, la colonne qui titre la carte — l'élève plutôt que la date
  /// qui ouvre la ligne de table.
  final int cardTitleColumn;

  const DataTableViewConfig({
    required this.columns,
    this.isLoading = false,
    this.isError = false,
    this.loadingLabel,
    this.emptyLabel,
    this.errorLabel,
    this.sortColumnIndex,
    this.sortAscending = true,
    this.onSortChanged,
    this.footer,
    this.density = DataTableDensity.comfortable,
    this.semanticsLabel,
    this.tone,
    this.minWidth,
    this.phoneLayout = DataTablePhoneLayout.table,
    this.cardTitleColumn = 0,
  });
}

/// Cf. [DataTableViewConfig.phoneLayout].
enum DataTablePhoneLayout {
  /// Les colonnes, comprimées (ou défilantes avec `minWidth`).
  table,

  /// Une carte par ligne : la première cellule en titre, les suivantes en
  /// « libellé de colonne : valeur ». Sans en-tête, donc sans tri.
  cards,
}

/// Interface abstraite pour une ligne de table de données.
///
/// Tout widget qui souhaite afficher une ligne dans [DataTableView] doit
/// implémenter cette interface.
abstract class DataTableRow {
  /// Identifiant unique de la ligne (utilisé pour les keys)
  String get id;

  /// Nom d'affichage principal (pour accessibilité, logs, etc.)
  String get displayName;

  /// Widget avatar à afficher (avatar d'étudiant, icone, etc.)
  Widget get avatar;

  /// Liste des widgets cellules (contenu des colonnes de données)
  ///
  /// Chaque élément doit être un widget simple (Text, Container, etc.)
  /// qu'on enrobera dans Expanded par [DataTableView].
  List<Widget> get cells;

  /// Widget trailing optionnel (bouton eye, actions, etc.)
  ///
  /// `null` → aucun widget trailing.
  Widget? get trailing;
}

/// Direction de tri pour les colonnes.
enum DataTableSortDirection { asc, desc }

/// Callback pour gérer un changement de tri.
///
/// `column` : colonne triée (numéro 0-based)
/// `ascending` : true si croissant, false si décroissant
typedef OnDataTableSort = void Function(int column, bool ascending);

/// Builder pour construire un header custom.
///
/// [sortColumn] : index de colonne activement triée (-1 si aucune)
/// [sortAscending] : direction du tri
/// [onSort] : callback appelé quand on clique sur une colonne
typedef DataTableHeaderBuilder =
    Widget Function(
      BuildContext context,
      int sortColumn,
      bool sortAscending,
      OnDataTableSort onSort,
    );

/// Builder pour construire une ligne custom.
typedef DataTableRowBuilder =
    Widget Function(
      BuildContext context,
      DataTableRow row,
      bool isEven,
      int index,
    );

/// Builder optionnel pour construire un footer custom.
typedef DataTableFooterBuilder =
    Widget Function(BuildContext context, int totalRowCount);

/// Callback appelé quand une ligne est cliquée ou sélectionnée.
typedef OnRowSelected<T extends DataTableRow> = void Function(T row);

/// Configuration optionnelle du comportement du tri.
class DataTableSortConfig {
  /// Colonne triée par défaut (0-based index)
  final int? initialSortColumn;

  /// Direction par défaut
  final bool initialSortAscending;

  /// Callback appelé quand le tri change
  final OnDataTableSort? onSortChanged;

  const DataTableSortConfig({
    this.initialSortColumn,
    this.initialSortAscending = true,
    this.onSortChanged,
  });
}

/// État de table pour tracking tri et sélection.
class DataTableState {
  final int? sortColumn;
  final bool sortAscending;
  final Set<String> selectedRowIds;

  const DataTableState({
    this.sortColumn,
    this.sortAscending = true,
    this.selectedRowIds = const {},
  });

  DataTableState copyWith({
    int? sortColumn,
    bool? sortAscending,
    Set<String>? selectedRowIds,
  }) {
    return DataTableState(
      sortColumn: sortColumn ?? this.sortColumn,
      sortAscending: sortAscending ?? this.sortAscending,
      selectedRowIds: selectedRowIds ?? this.selectedRowIds,
    );
  }
}
