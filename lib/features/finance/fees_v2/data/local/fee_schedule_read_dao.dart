import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_item.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/models/fee_tariff_local_model.dart';

/// Lit le barème d'une année sur la tablette : `ref_fee_items` et les lignes
/// de `ref_fee_tariffs` qui portent un frais (palier v204).
///
/// Une ligne **archivée** (couple frais et niveau retiré, §1.5) n'est pas
/// lue : l'écran barème la cache, l'encaissement lit encore ses créances.
class FeeScheduleReadDao {
  final Database _db;

  const FeeScheduleReadDao(this._db);

  Future<List<FeeItem>> itemsOf(String academicYearId) async {
    final itemRows = await _db.query(
      'ref_fee_items',
      where: 'academic_year_id = ? AND archived = 0',
      whereArgs: [academicYearId],
      orderBy: 'sort_order, name COLLATE NOCASE, id',
    );
    final tariffRows = await _db.query(
      'ref_fee_tariffs',
      where:
          'academic_year_id = ? AND fee_item_id IS NOT NULL AND archived = 0',
      whereArgs: [academicYearId],
      orderBy: 'installment_rank, due_at, id',
    );
    final tariffs = tariffRows.map(FeeTariffLocalModel.fromMap).toList();

    final byItem = <String, Map<String, List<FeeInstallment>>>{};
    final firstTariff = <String, FeeTariffLocalModel>{};
    for (final t in tariffs) {
      final itemId = t.feeItemId!;
      final level = t.schoolLevelId;
      if (level == null) continue;
      firstTariff.putIfAbsent(itemId, () => t);
      final levels = byItem.putIfAbsent(itemId, () => {});
      final list = levels.putIfAbsent(level, () => []);
      list.add(
        FeeInstallment(
          tariffId: t.id,
          rank: t.installmentRank ?? list.length + 1,
          dueDay: SchoolTime.dueDay(t.dueAt),
          amountInCents: t.amountInCents,
        ),
      );
    }
    for (final levels in byItem.values) {
      for (final list in levels.values) {
        list.sort((a, b) => a.rank.compareTo(b.rank));
      }
    }

    final items = <FeeItem>[];
    final known = <String>{};
    for (final r in itemRows) {
      final id = r['id'] as String;
      known.add(id);
      items.add(
        FeeItem(
          id: id,
          name: r['name'] as String,
          feeCode: r['fee_code'] as String,
          currency: r['currency'] as String,
          sortOrder: (r['sort_order'] as int?) ?? 0,
          byLevel: byItem[id] ?? const {},
        ),
      );
    }
    // Une échéance qui nomme un frais absent du bloc `feeItems[]` (bundle
    // d'un serveur partiel) reste visible : le frais se reconstitue depuis
    // sa première ligne, après les autres.
    for (final entry in firstTariff.entries) {
      if (known.contains(entry.key)) continue;
      final t = entry.value;
      items.add(
        FeeItem(
          id: entry.key,
          name: t.label,
          feeCode: t.feeCode,
          currency: t.currency,
          sortOrder: 1 << 30,
          byLevel: byItem[entry.key]!,
        ),
      );
    }
    return items;
  }

  /// Les natures proposées à la saisie, dans l'ordre de l'école.
  Future<List<FeeNature>> naturesOf(String schoolId) async {
    final rows = await _db.query(
      'ref_fee_code_sections',
      where: 'school_id = ? AND active = 1',
      whereArgs: [schoolId],
      orderBy: 'sort_order, code',
    );
    return [
      for (final r in rows)
        FeeNature(code: r['code'] as String, label: r['label'] as String),
    ];
  }
}
