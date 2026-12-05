import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/documents/data/local/editique_cache_dao.dart';
import 'package:school_app_flutter/features/documents/domain/cache/editique_cache_entitlement.dart';
import 'package:school_app_flutter/features/documents/domain/entities/editique_cache_entry.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/dao/payment_receipt_lookup_dao.dart';
import 'package:school_app_flutter/features/finance/offline/data/receipt/payment_receipt_resolver_impl.dart';
import 'package:school_app_flutter/features/finance/offline/domain/payment_receipt_resolver.dart';

import '../../../../documents/data/local/editique_cache_fixtures.dart';
import '../../../../offline_full_db.dart';

/// Une pièce apprise par le pull des pièces : métadonnées seules, aucun octet
/// téléchargé sur cette tablette.
EditiqueCacheEntry _knownOnly({
  String documentNumber = 'CF-RC-2627-000279',
  int? cancelledAt,
  String? cancellationReason,
  int? emittedAt,
  String? verificationUrl,
}) => EditiqueCacheEntry(
  id: 'c-9',
  documentId: 'doc-9',
  documentNumber: documentNumber,
  docType: 'RC',
  studentId: 's-1',
  schoolId: 'school-1',
  ownerUid: 'u-1',
  sizeBytes: 0,
  cancelledAt: cancelledAt,
  cancellationReason: cancellationReason,
  emittedAt: emittedAt,
  verificationUrl: verificationUrl,
  createdAt: 2000,
  lastAccessedAt: 3000,
);

class _Access implements EditiqueCacheAccess {
  bool entitled = true;

  @override
  Future<bool> isEntitled() async => entitled;
}

/// Le résolveur lit DEUX fichiers, comme en production : la base de l'école
/// (sans le cache des pièces) et `device.db` (sans `payments`). Une jointure
/// entre les deux lèverait ici au lieu de passer.
void main() {
  late Database school;
  late Database device;
  late EditiqueCacheDao cache;
  late _Access access;
  late PaymentReceiptResolverImpl resolver;

  setUp(() async {
    school = await openTenantTestDb();
    device = await openDeviceTestDb();
    cache = EditiqueCacheDao(device);
    access = _Access();
    resolver = PaymentReceiptResolverImpl(
      local: PaymentReceiptLookupDao(school),
      cache: cache,
      access: access,
      currentUser: CurrentUserContext()..set('u-1', schoolId: 'school-1'),
    );
  });

  tearDown(() async {
    await school.close();
    await device.close();
  });

  Future<void> seedPayment({
    String? receiptId,
    int? cancelledAt,
    String? bookNumber,
  }) => school.insert('payments', {
    'receipt_number_sent': bookNumber,
    'id': 'p-1',
    'client_uuid': 'p-1',
    'student_id': 's-1',
    'paid_at': '2026-09-25T13:11:41Z',
    'receipt_id': receiptId,
    'cancelled_at': cancelledAt,
    'sync_status': 'SYNCED',
  });

  Future<void> seedLocalDocument({
    required String number,
    required String status,
    String? provisionalNumber,
    String? emittedOn,
    String? verificationUrl,
    int? edition,
  }) => school.insert('generated_documents', {
    'id': 'gd-1',
    'doc_domain': 'PAYMENT',
    'payment_id': 'p-1',
    'doc_type': 'RC',
    'number': number,
    'provisional_number': provisionalNumber,
    'status': status,
    'emitted_on': emittedOn,
    'verification_url': verificationUrl,
    'edition': edition,
  });

  // Numérotation par édition (V200 du back) : le remplaçant reprend le numéro
  // du reçu annulé. C'est lui, et non l'annulé, que la fiche doit montrer.
  group('deux éditions d un même numéro', () {
    const number = 'CF-RC-2627-000263';
    const urlV1 = 'https://verify.eteeloconnect.com/d/edition-1';
    const urlV2 = 'https://verify.eteeloconnect.com/d/edition-2';

    Future<void> cacheCancelledFirstEdition() => cache.upsert(
      cacheEntry(
        id: 'c-1',
        documentId: 'doc-1',
        documentNumber: number,
        cancelledAt: 5000,
        cancellationReason: 'Mauvais montant',
      ),
    );

    test(
      'le remplaçant n est pas dit annulé par la pièce qu il remplace',
      () async {
        await seedPayment(receiptId: 'doc-2');
        await seedLocalDocument(
          number: number,
          status: 'DEFINITIVE',
          verificationUrl: urlV2,
          edition: 2,
        );
        await cacheCancelledFirstEdition();

        final receipt = await resolver.resolve('p-1');

        expect(receipt.number, number);
        expect(receipt.isCancelled, isFalse);
        expect(receipt.cacheEntry, isNull);
        expect(receipt.verificationUrl, urlV2);
        expect(receipt.edition, 2);
      },
    );

    test(
      'une réédition apprise par le pull prime sur la ligne locale',
      () async {
        await seedPayment(receiptId: 'doc-2');
        await seedLocalDocument(
          number: number,
          status: 'DEFINITIVE',
          verificationUrl: urlV1,
          edition: 1,
        );
        await cache.upsert(
          cacheEntry(
            id: 'c-2',
            documentId: 'doc-2',
            documentNumber: number,
            verificationUrl: urlV2,
            edition: 2,
          ),
        );

        final receipt = await resolver.resolve('p-1');

        expect(receipt.verificationUrl, urlV2);
        expect(receipt.edition, 2);
      },
    );

    test('le versement d origine garde son reçu annulé', () async {
      await seedPayment(receiptId: 'doc-1', cancelledAt: 5000);
      await cacheCancelledFirstEdition();
      await cache.upsert(
        cacheEntry(id: 'c-2', documentId: 'doc-2', documentNumber: number),
      );

      final receipt = await resolver.resolve('p-1');

      expect(receipt.cacheEntry?.documentId, 'doc-1');
      expect(receipt.isReceiptCancelled, isTrue);
    });
  });

  // FAC-01 : le numéro du carnet s'imprime tout de suite, et cède la place
  // au numéro scellé dès que le serveur en rend un.
  group('carnet de reçus', () {
    test('pas encore scellé : le numéro du carnet, imprimable', () async {
      await seedPayment(bookNumber: 'CF-RC-2627-C2-000437');
      await seedLocalDocument(
        number: 'PROV-0CB02AF9',
        status: 'PROVISIONAL',
        provisionalNumber: 'PROV-0CB02AF9',
      );
      final receipt = await resolver.resolve('p-1');
      expect(receipt.number, 'CF-RC-2627-C2-000437');
      expect(receipt.status, PaymentReceiptStatus.book);
      expect(receipt.isPrintable, isTrue);
      expect(receipt.isDefinitive, isFalse);
    });

    test('scellé sous un autre numéro (refusé) : le scellé gagne', () async {
      await seedPayment(receiptId: 'doc-1', bookNumber: 'CF-RC-2627-C2-000437');
      await seedLocalDocument(
        number: 'CF-RC-2627-000901',
        status: 'DEFINITIVE',
        provisionalNumber: 'PROV-0CB02AF9',
      );
      final receipt = await resolver.resolve('p-1');
      expect(receipt.number, 'CF-RC-2627-000901');
      expect(receipt.isDefinitive, isTrue);
    });
  });

  test('le numéro scellé local passe en premier', () async {
    await seedPayment(receiptId: 'doc-1');
    await seedLocalDocument(
      number: 'CF-RC-2627-000263',
      status: 'DEFINITIVE',
      provisionalNumber: 'PROV-0CB02AF9',
    );

    final receipt = await resolver.resolve('p-1');

    expect(receipt.number, 'CF-RC-2627-000263');
    expect(receipt.status, PaymentReceiptStatus.definitive);
    expect(receipt.documentId, 'doc-1');
  });

  // Le cas TSHIALA Gloredi : versement encaissé sur l'autre caisse, aucune
  // ligne locale, reçu seulement appris par le pull des pièces (sans PDF).
  test('un versement d ailleurs lit son numéro dans le cache', () async {
    await seedPayment(receiptId: 'doc-9');
    await cache.upsert(_knownOnly(documentNumber: 'CF-RC-2627-000279'));

    final receipt = await resolver.resolve('p-1');

    expect(receipt.number, 'CF-RC-2627-000279');
    expect(receipt.isDefinitive, isTrue);
    expect(receipt.cacheEntry?.hasBytes, isFalse);
  });

  // Le QR du ticket : l'URL du reçu IMPRIMÉ, jamais celle d'une autre pièce.
  group('URL de vérification', () {
    const url = 'https://api.eteelo.com/verify/RC/doc-1';

    test('la ligne scellée locale la donne', () async {
      await seedPayment(receiptId: 'doc-1');
      await seedLocalDocument(
        number: 'CF-RC-2627-000263',
        status: 'DEFINITIVE',
        verificationUrl: url,
      );

      expect((await resolver.resolve('p-1')).verificationUrl, url);
    });

    test('un versement d ailleurs la lit dans le cache', () async {
      await seedPayment(receiptId: 'doc-9');
      await cache.upsert(_knownOnly(verificationUrl: url));

      expect((await resolver.resolve('p-1')).verificationUrl, url);
    });

    test('jamais celle d une pièce rééditée sous un autre numéro', () async {
      await seedPayment(receiptId: 'doc-9');
      await seedLocalDocument(
        number: 'CF-RC-2627-000263',
        status: 'DEFINITIVE',
      );
      await cache.upsert(
        _knownOnly(documentNumber: 'CF-RC-2627-000279', verificationUrl: url),
      );

      expect((await resolver.resolve('p-1')).verificationUrl, isNull);
    });

    test('un reçu encore provisoire n en a pas', () async {
      await seedPayment();
      await seedLocalDocument(
        number: 'PROV-0CB02AF9',
        status: 'PROVISIONAL',
        verificationUrl: url,
      );

      expect((await resolver.resolve('p-1')).verificationUrl, isNull);
    });
  });

  group('jour d émission', () {
    test('la ligne scellée locale le donne', () async {
      await seedPayment(receiptId: 'doc-1');
      await seedLocalDocument(
        number: 'CF-RC-2627-000263',
        status: 'DEFINITIVE',
        emittedOn: '2026-10-27',
      );

      expect((await resolver.resolve('p-1')).emittedOn, '2026-10-27');
    });

    test('un versement d ailleurs le lit dans le cache, en UTC', () async {
      await seedPayment(receiptId: 'doc-9');
      await cache.upsert(
        _knownOnly(
          emittedAt: DateTime.utc(2026, 10, 27).millisecondsSinceEpoch,
        ),
      );

      expect((await resolver.resolve('p-1')).emittedOn, '2026-10-27');
    });

    // Le cas d'après la montée en v71 : la ligne scellée avant n'a pas de jour.
    test('scellé sans jour : le cache le donne pour le même numéro', () async {
      await seedPayment(receiptId: 'doc-9');
      await seedLocalDocument(
        number: 'CF-RC-2627-000279',
        status: 'DEFINITIVE',
      );
      await cache.upsert(
        _knownOnly(
          emittedAt: DateTime.utc(2026, 10, 27).millisecondsSinceEpoch,
        ),
      );

      expect((await resolver.resolve('p-1')).emittedOn, '2026-10-27');
    });

    // `receipt_id` peut viser une pièce rééditée quand la ligne locale garde
    // l'ancien numéro : son jour n'est pas celui du numéro imprimé.
    test('jamais le jour d une autre pièce que celle imprimée', () async {
      await seedPayment(receiptId: 'doc-9');
      await seedLocalDocument(
        number: 'CF-RC-2627-000263',
        status: 'DEFINITIVE',
      );
      await cache.upsert(
        _knownOnly(
          documentNumber: 'CF-RC-2627-000279',
          emittedAt: DateTime.utc(2026, 10, 27).millisecondsSinceEpoch,
        ),
      );

      final receipt = await resolver.resolve('p-1');

      expect(receipt.number, 'CF-RC-2627-000263');
      expect(receipt.emittedOn, isNull);
    });

    test('un reçu encore provisoire n en a pas', () async {
      await seedPayment();
      await seedLocalDocument(
        number: 'PROV-0CB02AF9',
        status: 'PROVISIONAL',
        emittedOn: '2026-10-27',
      );

      expect((await resolver.resolve('p-1')).emittedOn, isNull);
    });
  });

  test('inconnu du cache : aucun numéro, mais l identifiant reste', () async {
    await seedPayment(receiptId: 'doc-9');

    final receipt = await resolver.resolve('p-1');

    expect(receipt.number, isNull);
    expect(receipt.status, PaymentReceiptStatus.unknown);
    expect(receipt.documentId, 'doc-9');
  });

  test('un encaissement de ce poste pas encore acquitté reste PROV', () async {
    await seedPayment();
    await seedLocalDocument(number: 'PROV-0CB02AF9', status: 'PROVISIONAL');

    final receipt = await resolver.resolve('p-1');

    expect(receipt.number, 'PROV-0CB02AF9');
    expect(receipt.status, PaymentReceiptStatus.provisional);
  });

  test('un reçu annulé connu du seul pull est vu annulé', () async {
    await seedPayment(receiptId: 'doc-9');
    await cache.upsert(
      _knownOnly(
        cancelledAt: 1790400000000,
        cancellationReason: 'Erreur de montant',
      ),
    );

    final receipt = await resolver.resolve('p-1');

    expect(receipt.isReceiptCancelled, isTrue);
    expect(receipt.isCancelled, isTrue);
  });

  test('un versement annulé par le serveur est vu annulé', () async {
    await seedPayment(receiptId: 'doc-9', cancelledAt: 1790400000000);

    final receipt = await resolver.resolve('p-1');

    expect(receipt.isPaymentCancelled, isTrue);
    expect(receipt.isCancelled, isTrue);
  });

  test('sans droit sur les pièces, le cache n est pas lu', () async {
    access.entitled = false;
    await seedPayment(receiptId: 'doc-9');
    await cache.upsert(cacheEntry(id: 'c-9', documentId: 'doc-9'));

    final receipt = await resolver.resolve('p-1');

    expect(receipt.number, isNull);
    expect(receipt.cacheEntry, isNull);
  });

  test('un versement introuvable rend un reçu inconnu', () async {
    final receipt = await resolver.resolve('p-absent');

    expect(receipt.status, PaymentReceiptStatus.unknown);
    expect(receipt.isCancelled, isFalse);
  });

  test('le repli court prend les huit premiers caractères', () {
    expect(
      PaymentReceiptReference.shortFallback(
        'edbbdddf-42a3-410e-bb13-8733d9ec2896',
      ),
      'EDBBDDDF',
    );
  });
}
