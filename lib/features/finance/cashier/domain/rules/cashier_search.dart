import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/rules/first_enrollment_text.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_query.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_student.dart';

/// Un cycle et ses classes, comptés sur les inscrits de l'année.
class CashierCycle {
  final String id;
  final String name;
  final String code;
  final int order;
  final List<CashierLevel> levels;

  const CashierCycle({
    required this.id,
    required this.name,
    this.code = '',
    required this.order,
    required this.levels,
  });

  int get studentCount =>
      levels.fold(0, (sum, level) => sum + level.studentCount);
}

/// Une classe (le niveau) et son nombre d'élèves.
class CashierLevel {
  final String id;
  final String name;
  final int order;
  final int studentCount;

  const CashierLevel({
    required this.id,
    required this.name,
    required this.order,
    required this.studentCount,
  });
}

/// La recherche de l'Encaissement v2 (spec R1, R2).
abstract final class CashierSearch {
  /// Les cycles et leurs classes, dans l'ordre de l'école ; un élève sans
  /// niveau ou sans cycle n'y figure pas (il se trouve par son nom).
  static List<CashierCycle> cyclesOf(Iterable<CashierStudent> students) {
    final cycles = <String, ({String name, String code, int order})>{};
    final levels = <String, Map<String, ({String name, int order, int n})>>{};
    for (final s in students) {
      final cycleId = s.cycleId;
      final levelId = s.levelId;
      if (cycleId == null || levelId == null) continue;
      cycles[cycleId] ??= (
        name: s.cycleName ?? '',
        code: s.cycleCode ?? '',
        order: s.cycleOrder,
      );
      final byLevel = levels[cycleId] ??= {};
      final known = byLevel[levelId];
      byLevel[levelId] = (
        name: s.levelName ?? '',
        order: s.levelOrder,
        n: (known?.n ?? 0) + 1,
      );
    }
    final result = [
      for (final entry in cycles.entries)
        CashierCycle(
          id: entry.key,
          name: entry.value.name,
          code: entry.value.code,
          order: entry.value.order,
          levels: [
            for (final level in levels[entry.key]!.entries)
              CashierLevel(
                id: level.key,
                name: level.value.name,
                order: level.value.order,
                studentCount: level.value.n,
              ),
          ]..sort(_byOrderThenName),
        ),
    ];
    return result..sort(
      (a, b) => a.order != b.order
          ? a.order.compareTo(b.order)
          : FirstEnrollmentText.compare(a.name, b.name),
    );
  }

  static int _byOrderThenName(CashierLevel a, CashierLevel b) =>
      a.order != b.order
      ? a.order.compareTo(b.order)
      : FirstEnrollmentText.compare(a.name, b.name);

  /// Les élèves qui répondent à [query], dans l'ordre alphabétique (NOM,
  /// post-nom, prénom). Le nom se cherche dans la classe, sinon le cycle,
  /// sinon toute l'école ; le matricule aussi, annuel ou classique, en
  /// « contient ».
  static List<CashierStudent> matching(
    Iterable<CashierStudent> students,
    CashierQuery query,
  ) {
    final text = query.text.trim();
    final matricule = FirstEnrollmentText.fold(text);
    return students.where((s) {
      if (query.levelId != null && s.levelId != query.levelId) return false;
      if (query.cycleId != null && s.cycleId != query.cycleId) return false;
      if (text.isEmpty) return true;
      final name = '${s.lastName} ${s.surname} ${s.firstName}';
      if (FirstEnrollmentText.startsWords(name, text)) return true;
      return matricule.isNotEmpty &&
          [s.matricule, s.classicMatricule].nonNulls.any(
            (own) => FirstEnrollmentText.fold(own).contains(matricule),
          );
    }).toList()..sort(byName);
  }

  static int byName(CashierStudent a, CashierStudent b) {
    for (final pair in [
      (a.lastName, b.lastName),
      (a.surname, b.surname),
      (a.firstName, b.firstName),
    ]) {
      final c = FirstEnrollmentText.compare(pair.$1, pair.$2);
      if (c != 0) return c;
    }
    return a.studentId.compareTo(b.studentId);
  }

  /// La page [query.page] de [rows], bornée à la dernière.
  static List<CashierStudent> pageOf(
    List<CashierStudent> rows,
    CashierQuery query,
  ) {
    if (rows.isEmpty) return const [];
    final last = (rows.length - 1) ~/ CashierQuery.pageSize;
    final page = query.page > last ? last : query.page;
    final start = page * CashierQuery.pageSize;
    final end = start + CashierQuery.pageSize;
    return rows.sublist(start, end > rows.length ? rows.length : end);
  }
}
