import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/my_schools/domain/my_schools.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/my_schools_dimensions.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_look.dart';

enum SchoolsOrder { lastOpened, todo, name, headcount, idle }

enum SchoolsLayout { cards, list }

/// Ce qu'on cherche parmi beaucoup d'écoles. `null` = le choix par défaut, qui
/// dépend du profil et du nombre d'écoles.
class SchoolsListQuery extends Equatable {
  static const int pageSize = 25;

  final String search;
  final String? province;
  final SchoolState? state;
  final SchoolsOrder? order;
  final SchoolsLayout? layout;

  /// À partir de 1.
  final int page;

  const SchoolsListQuery({
    this.search = '',
    this.province,
    this.state,
    this.order,
    this.layout,
    this.page = 1,
  });

  bool get hasFilter => search.isNotEmpty || province != null || state != null;

  /// Tout changement de filtre ramène à la première page.
  SchoolsListQuery copyWith({
    String? search,
    String? Function()? province,
    SchoolState? Function()? state,
    SchoolsOrder? order,
    SchoolsLayout? layout,
    int page = 1,
  }) => SchoolsListQuery(
    search: search ?? this.search,
    province: province == null ? this.province : province(),
    state: state == null ? this.state : state(),
    order: order ?? this.order,
    layout: layout ?? this.layout,
    page: page,
  );

  /// Sans filtre, l'ordre et la présentation gardés.
  SchoolsListQuery get cleared =>
      SchoolsListQuery(order: order, layout: layout);

  @override
  List<Object?> get props => [search, province, state, order, layout, page];
}

/// Les écoles à montrer pour une [query].
class SchoolsListing {
  final MySchools schools;
  final SchoolsDashboard? dashboard;
  final SchoolsListQuery query;

  const SchoolsListing(this.schools, this.dashboard, this.query);

  /// Les filtres n'apparaissent que s'ils servent (R7).
  bool get hasFilters =>
      schools.isPlatform ||
      schools.schools.length > MySchoolsDimensions.cardsUpTo;

  SchoolsLayout get layout =>
      query.layout ??
      (schools.schools.length > MySchoolsDimensions.cardsUpTo
          ? SchoolsLayout.list
          : SchoolsLayout.cards);

  /// « Ouverte en dernier » ne dit rien à l'équipe ; « sans activité » ne se
  /// sait que d'elle.
  List<SchoolsOrder> get orders => [
    if (!schools.isPlatform) SchoolsOrder.lastOpened,
    SchoolsOrder.todo,
    SchoolsOrder.name,
    SchoolsOrder.headcount,
    if (schools.isPlatform) SchoolsOrder.idle,
  ];

  SchoolsOrder get order =>
      orders.contains(query.order) ? query.order! : orders.first;

  /// La casse et les accents ne font pas deux provinces.
  List<String> get provinces {
    final byKey = <String, String>{};
    for (final school in schools.schools) {
      final province = school.province?.trim() ?? '';
      if (province.isEmpty) continue;
      byKey.putIfAbsent(SchoolLook.fold(province), () => province);
    }
    return byKey.values.toList()
      ..sort((a, b) => SchoolLook.fold(a).compareTo(SchoolLook.fold(b)));
  }

  /// Recherche et province, avant l'état : ce que comptent les puces d'état.
  List<MySchool> get _found {
    final search = SchoolLook.fold(query.search);
    final province = query.province == null
        ? null
        : SchoolLook.fold(query.province!);
    return [
      for (final school in schools.schools)
        if ((province == null ||
                SchoolLook.fold(school.province ?? '') == province) &&
            (search.isEmpty ||
                [
                  school.name,
                  school.municipality,
                  dashboard?.byId(school.id)?.principal,
                ].any((text) => SchoolLook.fold(text ?? '').contains(search))))
          school,
    ];
  }

  Map<SchoolState, int> get states {
    final counts = <SchoolState, int>{};
    for (final school in _found) {
      final state = dashboard?.byId(school.id)?.state;
      if (state != null) counts[state] = (counts[state] ?? 0) + 1;
    }
    return counts;
  }

  int get found => _found.length;

  List<MySchool> get all {
    final kept = [
      for (final school in _found)
        if (query.state == null ||
            dashboard?.byId(school.id)?.state == query.state)
          school,
    ];
    // Le serveur donne déjà la dernière ouverte en tête.
    if (order == SchoolsOrder.lastOpened) return kept;
    int byName(MySchool a, MySchool b) =>
        SchoolLook.fold(a.name).compareTo(SchoolLook.fold(b.name));
    SchoolFigures? of(MySchool s) => dashboard?.byId(s.id);
    int rank(MySchool school) => switch (order) {
      SchoolsOrder.todo =>
        // Une urgence passe devant n'importe quel nombre de points.
        (of(school)?.issues ?? const <SchoolIssue>[]).fold(
          0,
          (sum, issue) =>
              sum + (issue.severity == IssueSeverity.urgent ? 1000 : 1),
        ),
      SchoolsOrder.headcount => of(school)?.students?.count ?? -1,
      SchoolsOrder.idle => _idle(of(school)?.usage),
      _ => 0,
    };
    return kept..sort((a, b) {
      final order = rank(b).compareTo(rank(a));
      return order != 0 ? order : byName(a, b);
    });
  }

  /// Jamais rien saisi : devant toutes les autres.
  static int _idle(UsageFigures? usage) => usage == null
      ? -1
      : usage.lastEntryAt == null
      ? 1 << 30
      : usage.idleSchoolDays;
}
