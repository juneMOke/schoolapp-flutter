import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_view_data.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/year_fees.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/rules/first_enrollment_order.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/rules/first_enrollment_rules.dart';

/// Projette les lignes de l'année sur une requête : périmètre (R1),
/// compteurs (R4), liste et critères (R5-R6), tri puis page (R8), groupes
/// par niveau (F9). Pur : la même entrée donne toujours la même page.
abstract final class FirstEnrollmentProjector {
  /// L'ordre des motifs dans la liste (spec §7).
  static const List<DossierGap> gapOrder = [
    DossierGap.guardian,
    DossierGap.address,
    DossierGap.previousYear,
    DossierGap.firstName,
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
    final matched = [
      for (final row in perimeter)
        if (FirstEnrollmentRules.inList(row, query.list, missing: missing) &&
            FirstEnrollmentRules.matches(row, query, today: today))
          row,
    ]..sort(FirstEnrollmentOrder.of(query.sort));

    const size = FirstEnrollmentQuery.pageSize;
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
      counts: countsOf(perimeter),
      levelGroups: query.view == FirstEnrollmentView.byLevel
          ? levelGroupsOf(matched)
          : const [],
      draftMatches: matched.where((r) => r.isDraft).length,
      unsentMatches: matched.where((r) => !r.isDraft && r.isUnsynced).length,
    );
  }

  static FirstEnrollmentCounts countsOf(List<FirstEnrollmentRow> perimeter) {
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
      ..sort((a, b) {
        if (a == null || b == null) return a == null ? (b == null ? 0 : 1) : -1;
        final ra = byLevel[a]!.first, rb = byLevel[b]!.first;
        final c = ra.cycleOrder.compareTo(rb.cycleOrder);
        return c != 0 ? c : ra.levelOrder.compareTo(rb.levelOrder);
      });
    return [for (final key in keys) _group(key, byLevel[key]!)];
  }

  static LevelGroup _group(String? levelId, List<FirstEnrollmentRow> rows) {
    final remaining = <String, int>{};
    for (final row in rows) {
      for (final line in row.fees.byCurrency) {
        if (line.remainingCents > 0) {
          remaining[line.currency] =
              (remaining[line.currency] ?? 0) + line.remainingCents;
        }
      }
    }
    final currencies = remaining.keys.toList()..sort(YearFees.currencyOrder);
    return LevelGroup(
      levelId: levelId,
      levelName: rows.first.levelName,
      cycleName: rows.first.cycleName,
      rows: rows,
      drafts: rows.where((r) => r.state == DossierState.draft).length,
      incomplete: rows.where((r) => r.state == DossierState.incomplete).length,
      withoutGuardian: rows.where((r) => r.isWithoutGuardian).length,
      remainingByCurrency: {for (final c in currencies) c: remaining[c]!},
    );
  }
}
