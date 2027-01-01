import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_sale_history_dao.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../offline_full_db.dart';

Future<void> _insertSale(
  Database db, {
  required String id,
  String schoolId = 'E1',
  String year = 'ay-1',
  required String soldAt,
  String? payerName,
  String payerLastName = 'Ndombo',
  String? payerMiddleName,
  String? payerFirstName,
  String syncStatus = 'SYNCED',
  String? receiptNumber,
}) => db.insert('boutique_sales', {
  'id': id,
  'school_id': schoolId,
  'academic_year_id': year,
  'payer_name': payerName,
  'payer_last_name': payerLastName,
  'payer_middle_name': payerMiddleName,
  'payer_first_name': payerFirstName,
  'payer_phone_number': '+243810220145',
  'sold_at': soldAt,
  'receipt_number': receiptNumber,
  'sync_status': syncStatus,
  'updated_at': 0,
});

Future<void> _insertLine(
  Database db, {
  required String id,
  required String saleId,
  int quantity = 1,
  int position = 0,
  String currency = 'USD',
}) => db.insert('boutique_sale_lines', {
  'id': id,
  'sale_id': saleId,
  'article_id': 'art-1',
  'article_label': 'Cahier',
  'quantity': quantity,
  'unit_price_in_cents': 1500,
  'line_total_in_cents': 1500 * quantity,
  // C'est la LIGNE qui porte la devise : le total de la vente s'en dérive.
  'currency': currency,
  'position': position,
});

void main() {
  late Database db;
  late BoutiqueSaleHistoryDao dao;

  setUp(() async {
    db = await openFullOfflineDb();
    dao = BoutiqueSaleHistoryDao(db);
  });
  tearDown(() async => db.close());

  group('la fiche d\'une vente', () {
    test('rend l\'en-tête ET ses lignes, dans l\'ordre du ticket', () async {
      // Relire la vente dans un autre ordre que le papier remis au client
      // ferait douter des deux.
      await _insertSale(db, id: 's-1', soldAt: '2026-08-30T09:00:00Z');
      await _insertLine(db, id: 'l-2', saleId: 's-1', position: 1);
      await _insertLine(db, id: 'l-1', saleId: 's-1', position: 0);

      final detail = await dao.saleById(schoolId: 'E1', saleId: 's-1');

      expect(detail, isNotNull);
      expect([for (final line in detail!.lines) line.id], ['l-1', 'l-2']);
    });

    test('la vente d\'une AUTRE école n\'est jamais ouverte', () async {
      // Un identifiant deviné ouvrirait la caisse de l'établissement voisin sur
      // une tablette partagée.
      await _insertSale(
        db,
        id: 's-eux',
        schoolId: 'E2',
        soldAt: '2026-08-30T09:00:00Z',
      );

      expect(await dao.saleById(schoolId: 'E1', saleId: 's-eux'), isNull);
    });

    test('une vente absente rend null, jamais une fiche vide', () async {
      expect(await dao.saleById(schoolId: 'E1', saleId: 'jamais-vue'), isNull);
    });

    test('« encaissé par » descend jusqu\'à la fiche', () async {
      // Sur une caisse tenue à plusieurs, c'est la seule ligne qui dit QUI a
      // pris l'argent.
      await _insertSale(db, id: 's-1', soldAt: '2026-08-30T09:00:00Z');
      await db.update(
        'boutique_sales',
        {'collected_by_name': 'Mbala Céline'},
        where: 'id = ?',
        whereArgs: ['s-1'],
      );

      final detail = await dao.saleById(schoolId: 'E1', saleId: 's-1');

      expect(detail!.sale.collectedByName, 'Mbala Céline');
    });
  });

  group('la trace d\'impression', () {
    test('une vente jamais imprimée ne porte aucune date', () async {
      await _insertSale(db, id: 's-1', soldAt: '2026-08-30T09:00:00Z');

      expect(await dao.ticketPrintedAt(schoolId: 'E1', saleId: 's-1'), isNull);
    });

    test('marquer l\'impression pose la date, et rien d\'autre', () async {
      // La trace n'est PAS de l'argent : elle ne doit toucher aucun montant, et
      // elle ne part jamais au serveur.
      await _insertSale(db, id: 's-1', soldAt: '2026-08-30T09:00:00Z');
      final at = DateTime.utc(2026, 8, 30, 10, 15);

      await dao.markTicketPrinted(
        saleId: 's-1',
        atMs: at.millisecondsSinceEpoch,
      );

      expect(
        await dao.ticketPrintedAt(schoolId: 'E1', saleId: 's-1'),
        DateTime.fromMillisecondsSinceEpoch(at.millisecondsSinceEpoch),
      );
      final rows = await db.query(
        'boutique_sales',
        where: 'id = ?',
        whereArgs: ['s-1'],
      );
      // « et rien d'autre » : la ligne n'est pas touchée par ailleurs. Le
      // montant a quitté la vente pour ses lignes, on vérifie donc ce qui reste.
      expect(rows.single['sync_status'], 'SYNCED');
    });

    test('la trace d\'une AUTRE école ne se lit pas', () async {
      await _insertSale(
        db,
        id: 's-eux',
        schoolId: 'E2',
        soldAt: '2026-08-30T09:00:00Z',
      );
      await dao.markTicketPrinted(saleId: 's-eux', atMs: 1);

      expect(
        await dao.ticketPrintedAt(schoolId: 'E1', saleId: 's-eux'),
        isNull,
      );
    });
  });
}
