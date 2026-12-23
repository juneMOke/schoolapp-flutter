import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/features/finance/fees_v2/data/local/fee_item_local_model.dart';

/// Écrit le bloc `feeItems[]` du bundle référentiel dans `ref_fee_items`.
///
/// Même miroir que la grille tarifaire (`replaceTariffsForYears`) : les frais
/// des années couvertes par le bundle sont **remplacés** — un frais retiré
/// côté serveur ne reste pas fantôme —, ceux des autres années ne bougent pas.
class FeeItemSyncDao {
  final Database _db;

  const FeeItemSyncDao(this._db);

  Future<void> replaceForYears(
    List<FeeItemLocalModel> items, {
    required List<String> academicYearIds,
  }) async {
    await _db.transaction((txn) async {
      if (academicYearIds.isNotEmpty) {
        final years = List.filled(academicYearIds.length, '?').join(', ');
        await txn.delete(
          'ref_fee_items',
          where: 'academic_year_id IN ($years)',
          whereArgs: academicYearIds,
        );
      }
      final batch = txn.batch();
      for (final item in items) {
        batch.insert(
          'ref_fee_items',
          item.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });
  }
}
