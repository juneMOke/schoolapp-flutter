import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/compare_columns.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

enum SchoolsTab { schools, dashboard }

/// Ce que l'écran montre, écrit dans son adresse : un rafraîchissement ou un
/// lien partagé y ramènent (Q2). Une valeur inconnue reprend le défaut.
class SchoolsAddress extends Equatable {
  final SchoolsTab tab;
  final CollectionPeriod period;

  /// `null` = tous les thèmes.
  final IssueTheme? theme;
  final CompareGroup? group;
  final CompareSort sort;

  /// L'école dont la fiche est ouverte.
  final String? sheetId;

  const SchoolsAddress({
    this.tab = SchoolsTab.schools,
    this.period = CollectionPeriod.currentMonth,
    this.theme,
    this.group,
    this.sort = const CompareSort(),
    this.sheetId,
  });

  factory SchoolsAddress.of(Uri uri) {
    final query = uri.queryParameters;
    final sort = (query['tri'] ?? '').split('.');
    return SchoolsAddress(
      tab: query['onglet'] == 'tableau'
          ? SchoolsTab.dashboard
          : SchoolsTab.schools,
      period:
          CollectionPeriod.values.asNameMap()[query['periode']] ??
          CollectionPeriod.currentMonth,
      theme: IssueTheme.values.asNameMap()[query['theme']],
      group: CompareGroup.values.asNameMap()[query['colonnes']],
      sort: CompareSort(
        column:
            CompareColumn.values.asNameMap()[sort.first] ??
            CompareColumn.headcount,
        ascending: sort.length > 1 && sort[1] == 'croissant',
      ),
      sheetId: query['fiche'],
    );
  }

  String get location {
    final query = {
      if (tab == SchoolsTab.dashboard) 'onglet': 'tableau',
      if (period != CollectionPeriod.currentMonth) 'periode': period.name,
      if (theme != null) 'theme': theme!.name,
      if (group != null) 'colonnes': group!.name,
      if (sort != const CompareSort())
        'tri': '${sort.column.name}${sort.ascending ? '.croissant' : ''}',
      'fiche': ?sheetId,
    };
    return Uri(
      path: AppRoutesNames.mySchoolsPath,
      queryParameters: query.isEmpty ? null : query,
    ).toString();
  }

  SchoolsAddress copyWith({
    SchoolsTab? tab,
    CollectionPeriod? period,
    IssueTheme? Function()? theme,
    CompareGroup? Function()? group,
    CompareSort? sort,
    String? Function()? sheetId,
  }) => SchoolsAddress(
    tab: tab ?? this.tab,
    period: period ?? this.period,
    theme: theme == null ? this.theme : theme(),
    group: group == null ? this.group : group(),
    sort: sort ?? this.sort,
    sheetId: sheetId == null ? this.sheetId : sheetId(),
  );

  @override
  List<Object?> get props => [tab, period, theme, group, sort, sheetId];
}
