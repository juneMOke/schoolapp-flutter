import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/features/result_documents/data/result_documents_api.dart';
import 'package:school_app_flutter/features/result_documents/data/result_documents_repository_impl.dart';
import 'package:school_app_flutter/features/result_documents/data/result_documents_wire.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_choice.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_failures.dart';

import '../presentation/documents_demo.dart';

class _MockApi extends Mock implements ResultDocumentsApi {}

class _MockConnectivity extends Mock implements ConnectivityService {}

DioException _refused(
  int status,
  String code, [
  Map<String, Object?>? details,
]) {
  final request = RequestOptions(path: '/');
  return DioException(
    requestOptions: request,
    type: DioExceptionType.badResponse,
    response: Response(
      requestOptions: request,
      statusCode: status,
      data: {'detailCode': code, 'message': 'x', 'details': ?details},
    ),
  );
}

void main() {
  late _MockApi api;
  late _MockConnectivity connectivity;
  late ResultDocumentsRepositoryImpl repository;

  setUp(() {
    api = _MockApi();
    connectivity = _MockConnectivity();
    when(connectivity.isOnline).thenAnswer((_) async => true);
    repository = ResultDocumentsRepositoryImpl(
      api: api,
      connectivity: connectivity,
    );
  });

  test(
    'le dépôt porte l’identifiant de l’appareil et les trois choix',
    () async {
      when(() => api.generate(any())).thenAnswer((_) async => demoDocument(1));
      await repository.generate(
        'y1',
        ResultDocumentChoice(
          kind: ResultDocumentKind.evolution,
          scope: ResultDocumentScope.student,
          scopeId: roomA,
          studentId: emmanuel,
          order: ResultDocumentOrder.alphabetical,
        ),
        id: 'gen-1',
      );
      final body =
          verify(() => api.generate(captureAny())).captured.single as Map;
      expect(body['id'], 'gen-1');
      expect(body['academicYearId'], 'y1');
      expect(body['document'], 'EVOLUTION');
      expect(body['scope'], 'STUDENT');
      expect(body['scopeId'], roomA);
      expect(body['studentId'], emmanuel);
      expect(body['ordre'], 'ALPHABETIQUE');
      expect(body['cibleKey'], isNull);
    },
  );

  test(
    '409 : l’identifiant de la génération en cours, s’il est donné',
    () async {
      when(
        () => api.generate(any()),
      ).thenThrow(_refused(409, 'DOCUMENT_RUNNING', {'id': 'autre'}));
      final result = await repository.generate(
        'y1',
        const ResultDocumentChoice(cibleKey: t2),
        id: 'a',
      );
      final failure = result.fold((f) => f, (_) => null);
      expect(failure, isA<ResultDocumentRunningFailure>());
      expect((failure! as ResultDocumentRunningFailure).runningId, 'autre');

      when(
        () => api.generate(any()),
      ).thenThrow(_refused(409, 'DOCUMENT_RUNNING'));
      final silent = await repository.generate(
        'y1',
        const ResultDocumentChoice(cibleKey: t2),
        id: 'a',
      );
      expect(
        silent.fold(
          (f) => (f as ResultDocumentRunningFailure).runningId,
          (_) => 0,
        ),
        isNull,
      );
    },
  );

  test('410 : le fichier provisoire a expiré', () async {
    when(
      () => api.file(any(), any()),
    ).thenThrow(_refused(410, 'DOCUMENT_FILES_EXPIRED'));
    final result = await repository.file('d', 1);
    expect(
      result.fold((f) => f, (_) => null),
      isA<ResultDocumentExpiredFailure>(),
    );
  });

  test('hors ligne, rien ne part', () async {
    when(connectivity.isOnline).thenAnswer((_) async => false);
    final result = await repository.preview(
      'y1',
      const ResultDocumentChoice(cibleKey: t2),
    );
    expect(result.fold((f) => f, (_) => null), isA<NetworkFailure>());
    verifyNever(() => api.preview(any()));
  });

  test('une ligne inconnue ne vide pas l’historique', () {
    final page = ResultDocumentsWire.page(
      demoHistory(
        items: [
          {...demoDocument(1), 'document': 'NOUVEAUTE'},
          demoDocument(2, origin: 'ECRAN', partial: 'Français'),
        ],
        running: 'g1',
      ),
    );
    expect(page.items, hasLength(1));
    expect(page.items.single.fromScreen, isTrue);
    expect(page.items.single.partial, 'Français');
    expect(page.runningId, 'g1');
  });

  test(
    'une partie d’écran ne se régénère pas ici ; le document entier, si',
    () {
      ResultDocument line(String? partial) => ResultDocumentsWire.document(
        demoDocument(1, origin: 'ECRAN', partial: partial, available: false),
      );
      expect(line('5 élèves').canRegenerate, isFalse);
      expect(line(null).canRegenerate, isTrue);
      expect(line(null).canOpen, isFalse);
    },
  );
}
