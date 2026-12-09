import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/crypto/sha256_hex.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/blob_cipher.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/blob_key_service.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/encrypted_blob_store.dart';
import 'package:school_app_flutter/features/bulletins/data/bulletins_api.dart';
import 'package:school_app_flutter/features/bulletins/data/bulletins_repository_impl.dart';
import 'package:school_app_flutter/features/bulletins/data/local/bulletins_local_store.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_cible.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_scelle.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../offline_full_db.dart';

class _Keys implements BlobKeyService {
  @override
  String get storageKey => AppConstants.bulletinsCacheKeyStorageKey;

  @override
  Future<BlobKey> getOrCreate() async => BlobKey(
    bytes: Uint8List.fromList(List<int>.generate(32, (i) => i)),
    createdNow: false,
  );

  @override
  Future<void> destroy() async {}
}

class _Ids implements IdGenerator {
  int _next = 0;

  @override
  String newId() => 'blob-${++_next}';
}

class _Net implements ConnectivityService {
  bool online = true;

  @override
  Future<bool> isOnline() async => online;

  @override
  Stream<bool> get onStatusChange => const Stream<bool>.empty();
}

/// Un serveur en mémoire : il répond `304` quand l'`ETag` reçu est le sien,
/// note ce qu'on lui demande, et peut couper le réseau.
class _Api implements BulletinsApi {
  Object? list = const [];
  String listEtag = '"L1"';
  Uint8List pdf = _pdf('a');
  int pdfCalls = 0;
  int listCalls = 0;
  final List<String?> etagsSeen = [];
  bool cut = false;

  RequestOptions get _options => RequestOptions(path: '/');

  void _maybeCut() {
    if (cut) {
      throw DioException(
        requestOptions: _options,
        type: DioExceptionType.connectionError,
      );
    }
  }

  @override
  Future<Response<Object?>> bulletins(
    Map<String, dynamic> query, {
    String? etag,
  }) async {
    _maybeCut();
    listCalls++;
    etagsSeen.add(etag);
    if (etag == listEtag) {
      return Response(requestOptions: _options, statusCode: 304);
    }
    return Response(
      requestOptions: _options,
      statusCode: 200,
      data: list,
      headers: Headers.fromMap({
        'etag': [listEtag],
      }),
    );
  }

  @override
  Future<Response<List<int>>> bulletinPdf(String bulletinId, {String? etag}) =>
      _servePdf(etag);

  @override
  Future<Response<List<int>>> classePdf(
    Map<String, dynamic> query, {
    String? etag,
  }) => _servePdf(etag);

  Future<Response<List<int>>> _servePdf(String? etag) async {
    _maybeCut();
    pdfCalls++;
    etagsSeen.add(etag);
    final tag = '"${pdf.length}-${pdf.last}"';
    if (etag == tag) {
      return Response(requestOptions: _options, statusCode: 304);
    }
    return Response(
      requestOptions: _options,
      statusCode: 200,
      data: pdf,
      headers: Headers.fromMap({
        'etag': [tag],
        'content-type': ['application/pdf'],
      }),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Un « PDF » distinct par graine : `%PDF` puis la graine.
Uint8List _pdf(String seed) =>
    Uint8List.fromList([0x25, 0x50, 0x44, 0x46, ...seed.codeUnits]);

void main() {
  late Database db;
  late Directory base;
  late _Api api;
  late _Net net;
  late BulletinsLocalStore store;
  late BulletinsRepositoryImpl repo;
  const cible = BulletinCible(classroomId: 'c', id: 'e1', etape: true);

  BulletinsLocalStore makeStore({int budget = 1 << 20}) => BulletinsLocalStore(
    db: db,
    blobs: EncryptedBlobStore(
      directoryName: 'bulletins',
      keyService: _Keys(),
      cipher: runBlobCipherTask,
      baseDirectory: () async => base,
    ),
    ids: _Ids(),
    budgetBytes: budget,
  );

  setUp(() async {
    db = await openFullOfflineDb();
    base = await Directory.systemTemp.createTemp('eteelo-bulletins-');
    api = _Api();
    net = _Net();
    store = makeStore();
    repo = BulletinsRepositoryImpl(api: api, connectivity: net, local: store);
  });

  tearDown(() async {
    await db.close();
    await base.delete(recursive: true);
  });

  Future<BulletinScelle> sealed(String id, Uint8List bytes) async =>
      BulletinScelle(
        id: id,
        nom: 'KALEMA',
        editiqueDocumentId: 'doc-$id',
        numero: 'N$id',
        empreinte: await sha256Hex(bytes),
      );

  group('liste gardée', () {
    setUp(() {
      api.list = [
        {
          'id': 'b1',
          'editiqueDocumentId': 'd1',
          'rang': 1,
          'eleve': {'nom': 'KALEMA'},
        },
      ];
    });

    test('200 puis 304 : la copie est reprise, l\'ETag renvoyé', () async {
      final first = (await repo.bulletins(cible)).getOrElse(() => throw 'x');
      expect(first.bulletins.single.id, 'b1');
      expect(first.horsLigne, isFalse);

      final second = (await repo.bulletins(cible)).getOrElse(() => throw 'x');
      expect(api.etagsSeen, [null, '"L1"']);
      expect(second.bulletins.single.id, 'b1');
      expect(second.horsLigne, isFalse);
    });

    test('hors ligne : la copie et sa date ; sans copie : l\'échec', () async {
      net.online = false;
      expect((await repo.bulletins(cible)).isLeft(), isTrue);

      net.online = true;
      await repo.bulletins(cible);
      net.online = false;
      final copy = (await repo.bulletins(cible)).getOrElse(() => throw 'x');
      expect(copy.horsLigne, isTrue);
      expect(copy.recueLe, isNotNull);
      expect(api.listCalls, 1);
    });

    test('réseau coupé en ligne : la copie plutôt que l\'erreur', () async {
      await repo.bulletins(cible);
      api.cut = true;
      final copy = (await repo.bulletins(cible)).getOrElse(() => throw 'x');
      expect(copy.horsLigne, isTrue);
    });

    test(
      'liste changée sur le serveur : la nouvelle remplace la copie',
      () async {
        await repo.bulletins(cible);
        api
          ..list = [
            {'id': 'b2', 'editiqueDocumentId': 'd2'},
          ]
          ..listEtag = '"L2"';
        final fresh = (await repo.bulletins(cible)).getOrElse(() => throw 'x');
        expect(fresh.bulletins.single.id, 'b2');
        net.online = false;
        final copy = (await repo.bulletins(cible)).getOrElse(() => throw 'x');
        expect(copy.bulletins.single.id, 'b2');
      },
    );
  });

  group('PDF d\'un élève', () {
    test('ouvert une fois, il s\'ouvre ensuite sans le serveur', () async {
      final b = await sealed('1', api.pdf);
      expect(await repo.detientPdf(b), isFalse);
      expect((await repo.bulletinPdf(b)).isRight(), isTrue);
      expect(api.pdfCalls, 1);
      expect(await repo.detientPdf(b), isTrue);

      // En ligne comme hors ligne : la copie de la bonne empreinte suffit.
      final again = await repo.bulletinPdf(b);
      net.online = false;
      final offline = await repo.bulletinPdf(b);
      expect(api.pdfCalls, 1);
      expect(again.getOrElse(() => throw 'x').bytes, api.pdf);
      expect(offline.getOrElse(() => throw 'x').bytes, api.pdf);
    });

    test('pièce remplacée (empreinte nouvelle) : retéléchargée', () async {
      final b = await sealed('1', api.pdf);
      await repo.bulletinPdf(b);
      api.pdf = _pdf('remplacée');
      final replaced = await sealed('1', api.pdf);
      final doc = await repo.bulletinPdf(replaced);
      expect(api.pdfCalls, 2);
      expect(doc.getOrElse(() => throw 'x').bytes, api.pdf);
      expect(await repo.detientPdf(replaced), isTrue);
    });

    test(
      'octets qui ne sont pas ceux annoncés : montrés, pas gardés',
      () async {
        final b = BulletinScelle(
          id: '1',
          nom: 'KALEMA',
          editiqueDocumentId: 'doc-1',
          empreinte: await sha256Hex(_pdf('autre')),
        );
        expect((await repo.bulletinPdf(b)).isRight(), isTrue);
        expect(await repo.detientPdf(b), isFalse);
      },
    );

    test('hors ligne et jamais ouvert : l\'échec réseau', () async {
      net.online = false;
      final b = await sealed('1', api.pdf);
      final result = await repo.bulletinPdf(b);
      expect(result.fold((f) => f, (_) => null), isA<NetworkFailure>());
    });
  });

  test('PDF de la classe : 304 ⇒ la copie gardée', () async {
    expect((await repo.classePdf(cible)).isRight(), isTrue);
    final again = await repo.classePdf(cible);
    expect(api.pdfCalls, 2);
    expect(api.etagsSeen.last, isNotNull);
    expect(again.getOrElse(() => throw 'x').bytes, api.pdf);
  });

  test('budget dépassé : les moins récemment ouverts partent', () async {
    store = makeStore(budget: 12);
    repo = BulletinsRepositoryImpl(api: api, connectivity: net, local: store);
    final pieces = <BulletinScelle>[];
    for (final seed in ['a', 'b', 'c']) {
      api.pdf = _pdf(seed);
      final b = await sealed(seed, api.pdf);
      pieces.add(b);
      await repo.bulletinPdf(b);
    }
    // 5 octets chacun, budget 12 : seuls les deux derniers restent.
    expect(await repo.detientPdf(pieces[0]), isFalse);
    expect(await repo.detientPdf(pieces[1]), isTrue);
    expect(await repo.detientPdf(pieces[2]), isTrue);
  });
}
