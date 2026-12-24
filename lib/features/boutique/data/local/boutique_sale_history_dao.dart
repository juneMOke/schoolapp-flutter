import 'package:school_app_flutter/features/boutique/data/local/boutique_sale_local_models.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_family.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/dashboard/provisional_sale_line.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/recorded_sale.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Lecture locale des ventes : les tickets provisoires d'une fenêtre, et une
/// vente entière pour sa fiche.
///
/// **Aucune écriture ici.** L'historique regarde l'argent, il n'y touche pas.
class BoutiqueSaleHistoryDao {
  final Database _db;

  const BoutiqueSaleHistoryDao(this._db);

  /// Les lignes des ventes de `[fromBound, toBound[` que le serveur n'a **pas
  /// encore acceptées** — en file ou en échec : les tickets provisoires que le
  /// tableau de bord ajoute aux chiffres du serveur.
  ///
  /// `SYNC_ERROR` (refus terminal) compte aussi, délibérément : l'argent est
  /// entré dans le tiroir et le reste, même si le serveur ne le comptera
  /// jamais. L'écran le montre au même titre que les tickets en file.
  ///
  /// La famille vient du catalogue local, en jointure **gauche** : un article
  /// retiré du catalogue garde sa ligne et son argent, sans famille.
  Future<List<ProvisionalSaleLine>> provisionalLines({
    required String schoolId,
    required String academicYearId,
    required String fromBound,
    required String toBound,
  }) async {
    final rows = await _db.rawQuery(
      '''
      SELECT
        s.id AS sale_id,
        s.sold_at AS sold_at,
        l.currency AS currency,
        l.line_total_in_cents AS line_total,
        l.quantity AS quantity,
        a.family AS family
      FROM boutique_sales s
      JOIN boutique_sale_lines l ON l.sale_id = s.id
      LEFT JOIN ref_boutique_articles a ON a.id = l.article_id
      WHERE s.school_id = ?
        AND s.academic_year_id = ?
        AND s.sync_status <> 'SYNCED'
        AND s.sold_at >= ?
        AND s.sold_at < ?
      ORDER BY s.sold_at ASC, l.position ASC
      ''',
      [schoolId, academicYearId, fromBound, toBound],
    );

    return [
      for (final row in rows)
        if (DateTime.tryParse(row['sold_at'] as String) case final soldAt?)
          ProvisionalSaleLine(
            saleId: row['sale_id'] as String,
            soldAt: soldAt.toUtc(),
            currency: row['currency'] as String,
            lineTotal: (row['line_total'] as num).toInt(),
            quantity: (row['quantity'] as num).toInt(),
            family: ArticleFamily.fromWire(row['family']),
          ),
    ];
  }

  /// Une vente entière — en-tête et lignes — pour la fiche de détail et pour
  /// la réimpression de son ticket.
  ///
  /// Rend `null` si la vente n'existe pas **pour cette école** : le scope n'est
  /// pas décoratif, un identifiant deviné ouvrirait la vente de l'établissement
  /// voisin sur une tablette partagée.
  Future<RecordedSale?> saleById({
    required String schoolId,
    required String saleId,
  }) async {
    final rows = await _db.query(
      'boutique_sales',
      where: 'id = ? AND school_id = ?',
      whereArgs: [saleId, schoolId],
      limit: 1,
    );
    if (rows.isEmpty) return null;

    final lines = await _db.query(
      'boutique_sale_lines',
      where: 'sale_id = ?',
      whereArgs: [saleId],
      // L'ordre de composition, celui du ticket : le relire dans un autre ordre
      // que le papier remis au client ferait douter des deux.
      orderBy: 'position ASC',
    );

    return RecordedSale(
      sale: BoutiqueSaleLocalModel.fromMap(rows.first),
      lines: [
        for (final line in lines) BoutiqueSaleLineLocalModel.fromMap(line),
      ],
    );
  }

  /// Le ticket a-t-il déjà été sorti de l'imprimante pour cette vente ?
  ///
  /// Renseignement d'affichage seul : il **n'interdit jamais** de réimprimer.
  /// Un papier se déchire, une imprimante se bloque à mi-course, et un client
  /// repart parfois sans son ticket — refuser la seconde sortie sur la foi
  /// d'une trace locale laisserait le guichet sans recours.
  Future<DateTime?> ticketPrintedAt({
    required String schoolId,
    required String saleId,
  }) async {
    final rows = await _db.query(
      'boutique_sales',
      columns: const ['ticket_printed_at'],
      where: 'id = ? AND school_id = ?',
      whereArgs: [saleId, schoolId],
      limit: 1,
    );
    final at = rows.isEmpty ? null : rows.first['ticket_printed_at'] as int?;
    return at == null ? null : DateTime.fromMillisecondsSinceEpoch(at);
  }

  /// Note qu'un ticket est sorti. **Ne touche à aucun montant** : la trace
  /// d'impression n'est pas de l'argent, et elle ne part jamais au serveur.
  Future<void> markTicketPrinted({required String saleId, required int atMs}) =>
      _db.update(
        'boutique_sales',
        {'ticket_printed_at': atMs},
        where: 'id = ?',
        whereArgs: [saleId],
      );
}
