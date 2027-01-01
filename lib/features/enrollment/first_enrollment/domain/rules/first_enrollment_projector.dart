import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_view_data.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/rules/first_enrollment_order.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/rules/first_enrollment_rules.dart';

/// Projette les lignes de l'année sur une requête : périmètre (R1),
/// compteurs sous les critères (R4, recette 15/12), liste et critères (R5-R6), tri puis page (R8), groupes
/// par niveau (F9). Pur : la même entrée donne toujours la même page.
abstract final class FirstEnrollmentProjector {
  /// L'ordre des motifs dans la liste (spec §7).
  static const List<DossierGap> gapOrder = [
    DossierGap.guardian,
    DossierGap.address,
    DossierGap.previousYear,
    DossierGap.firstName,
    // Avenant du 18/12 : en dernier, comme au serveur.
    DossierGap.birthDate,
    DossierGap.birthPlace,
    // v7 (contrat v2.2, avenant A4) : en dernier, comme au serveur.
    DossierGap.nationality,
  ];

  static FirstEnrollmentViewData project(
    List<FirstEnrollmentRow> rows,
    FirstEnrollmentQuery query, {
    required String? formerSource,
    required DateTime today,
  }) {
    final perimeter = [
      for (final row in rows)
        if (FirstEnrollmentRules.inPerimeter(row, formerSource)) row,
    ];
    final missing = query.list == FirstEnrollmentList.incomplete
        ? query.missing
        : null;
    // Recette 15/12 : les compteurs des listes suivent les critères de la
    // recherche (niveau, classe, nom…) ; « sur N » garde tout le périmètre.
    final searched = [
      for (final row in perimeter)
        if (FirstEnrollmentRules.matches(row, query, today: today)) row,
    ];
    // R16 : « Masquer les désactivés » les retire des compteurs (sauf celui
    // des Désactivés) et de toute liste autre que Désactivés.
    final deactivated = [
      for (final row in searched)
        if (row.state == DossierState.deactivated) row,
    ];
    final visible = query.hideDeactivated
        ? [
            for (final row in searched)
              if (row.state != DossierState.deactivated) row,
          ]
        : searched;
    final listed = query.hidesDeactivatedRows ? visible : searched;
    final matched = [
      for (final row in listed)
        if (FirstEnrollmentRules.inList(row, query.list, missing: missing)) row,
    ]..sort(FirstEnrollmentOrder.of(query.sort));

    final size = query.pageSize < 1
        ? FirstEnrollmentQuery.defaultPageSize
        : query.pageSize;
    final pageCount = matched.isEmpty ? 1 : (matched.length + size - 1) ~/ size;
    final page = query.page.clamp(0, pageCount - 1);
    final start = page * size;
    final end = (start + size).clamp(0, matched.length);

    return FirstEnrollmentViewData(
      pageRows: matched.sublist(start.clamp(0, matched.length), end),
      matchCount: matched.length,
      perimeterCount: perimeter.length,
      pageCount: pageCount,
      page: page,
      counts: countsOf(
        visible,
        deactivated: query.hideDeactivated ? deactivated.length : null,
      ),
      levelGroups: query.view == FirstEnrollmentView.byLevel
          ? levelGroupsOf(matched)
          : const [],
      draftMatches: matched.where((r) => r.isDraft).length,
      unsentMatches: matched.where((r) => !r.isDraft && r.isUnsynced).length,
      hiddenDeactivated: query.hideDeactivated ? deactivated.length : 0,
    );
  }

  /// [deactivated] : le compte des Désactivés quand [perimeter] les a
  /// retirés (R16) — la liste Désactivés garde le sien.
  static FirstEnrollmentCounts countsOf(
    List<FirstEnrollmentRow> perimeter, {
    int? deactivated,
  }) {
    final byList = {for (final list in FirstEnrollmentList.values) list: 0};
    final byGap = <DossierGap, int>{};
    for (final row in perimeter) {
      for (final list in FirstEnrollmentList.values) {
        if (FirstEnrollmentRules.inList(row, list)) {
          byList[list] = byList[list]! + 1;
        }
      }
      if (row.state == DossierState.incomplete) {
        for (final gap in row.gaps) {
          byGap[gap] = (byGap[gap] ?? 0) + 1;
        }
      }
    }
    if (deactivated != null) {
      byList[FirstEnrollmentList.deactivated] = deactivated;
    }
    return FirstEnrollmentCounts(
      byList: byList,
      byGap: {
        for (final gap in gapOrder)
          if ((byGap[gap] ?? 0) > 0) gap: byGap[gap]!,
      },
    );
  }

  /// Un groupe par niveau, dans l'ordre des cycles puis des niveaux ; les
  /// lignes gardent l'ordre du tri ; « niveau non choisi » en dernier.
  static List<LevelGroup> levelGroupsOf(List<FirstEnrollmentRow> sorted) {
    final byLevel = <String?, List<FirstEnrollmentRow>>{};
    for (final row in sorted) {
      (byLevel[row.levelId] ??= []).add(row);
    }
    final keys = byLevel.keys.toList()
      ..sort(
        (a, b) =>
            FirstEnrollmentOrder.level(byLevel[a]!.first, byLevel[b]!.first),
      );
    return [for (final key in keys) _group(key, byLevel[key]!)];
  }

  static LevelGroup _group(String? levelId, List<FirstEnrollmentRow> rows) {
    return LevelGroup(
      levelId: levelId,
      levelName: rows.first.levelName,
      cycleName: rows.first.cycleName,
      rows: rows,
      drafts: rows.where((r) => r.state == DossierState.draft).length,
      incomplete: rows.where((r) => r.state == DossierState.incomplete).length,
      withoutGuardian: rows.where((r) => r.isWithoutGuardian).length,
    );
  }
}
