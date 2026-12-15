import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/data/first_enrollment_documents_api.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/data/first_enrollment_documents_repository_impl.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/data/first_enrollment_export_params.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/repositories/first_enrollment_documents_repository.dart';

/// Un serveur simulé : rend un PDF (ou un classeur) et garde la requête ;
/// ou lève l'échec que l'intercepteur aurait rangé dans l'erreur Dio.
class _Server implements HttpClientAdapter {
  final Failure? failure;
  RequestOptions? request;

  _Server({this.failure});

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    final f = failure;
    if (f != null) {
      throw DioException(
        requestOptions: options,
        response: Response(requestOptions: options, statusCode: 422),
        error: f,
      );
    }
    final pdf =
        options.path.endsWith('.pdf') || options.path.endsWith('sheets');
    return ResponseBody.fromBytes(
      pdf ? utf8.encode('%PDF-1.7 …') : [0x50, 0x4B, 0x03, 0x04, 0],
      200,
      headers: {
        Headers.contentTypeHeader: [
          pdf
              ? 'application/pdf'
              : 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        ],
        if (pdf) 'x-document-number': ['LN-2026-000042'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('paramètres de l’export (contrat §3)', () {
    test('list et missing en MAJUSCULES, period et sort en minuscules', () {
      final params = FirstEnrollmentExportParams.of(
        const FirstEnrollmentQuery(
          list: FirstEnrollmentList.incomplete,
          missing: DossierGap.guardian,
          levelId: 'p1',
          lastName: '  KABONGO ',
          period: EnrolledPeriod.week,
          sort: FirstEnrollmentSort.outstanding,
        ),
      );
      expect(params, {
        'list': 'INCOMPLETE',
        'missing': 'GUARDIAN',
        'levelId': 'p1',
        'lastName': 'KABONGO',
        'period': 'week',
        'sort': 'outstanding',
      });
    });

    test('un motif hors « à compléter » ne part pas (400 sinon)', () {
      final params = FirstEnrollmentExportParams.of(
        const FirstEnrollmentQuery(
          list: FirstEnrollmentList.withoutGuardian,
          missing: DossierGap.address,
        ),
      );
      expect(params['list'], 'WITHOUT_GUARDIAN');
      expect(params.containsKey('missing'), isFalse);
      expect(params.containsKey('period'), isFalse);
    });

    test('la liste « Brouillons » n’a pas d’export', () {
      expect(
        FirstEnrollmentExportParams.listOf(FirstEnrollmentList.drafts),
        isNull,
      );
    });
  });

  group('routes', () {
    late _Server server;
    late FirstEnrollmentDocumentsRepository repo;

    void mount({Failure? failure}) {
      server = _Server(failure: failure);
      repo = FirstEnrollmentDocumentsRepositoryImpl(
        FirstEnrollmentDocumentsApi(
          Dio()..httpClientAdapter = server,
          const {},
        ),
      );
    }

    test(
      'le PDF de la liste porte le numéro LN de X-Document-Number',
      () async {
        mount();
        final result = await repo.listExport(
          const FirstEnrollmentQuery(),
          pdf: true,
        );
        final doc = result.getOrElse(() => throw StateError('échec'));
        expect(
          server.request!.path,
          '/api/v1/enrollments/first-enrollment.pdf',
        );
        expect(server.request!.queryParameters, {
          'list': 'ALL',
          'sort': 'newest',
        });
        expect(doc.reference, 'LN-2026-000042');
      },
    );

    test(
      'l’Excel de la sélection part en POST, avec les ids et le tri',
      () async {
        mount();
        await repo.selectionExport(['e1', 'e2'], FirstEnrollmentSort.name);
        expect(server.request!.method, 'POST');
        expect(
          server.request!.path,
          '/api/v1/enrollments/first-enrollment/selection.xlsx',
        );
        expect(server.request!.data, {
          'enrollmentIds': ['e1', 'e2'],
          'sort': 'name',
        });
      },
    );

    test('les fiches partent en un seul POST', () async {
      mount();
      final result = await repo.sheets(['e1', 'e2']);
      expect(result.isRight(), isTrue);
      expect(server.request!.path, '/api/v1/enrollments/sheets');
      expect(server.request!.data, {
        'enrollmentIds': ['e1', 'e2'],
      });
    });

    test('un lot refusé nomme ses dossiers', () async {
      mount(
        failure: const ApiValidationFailure(
          code: ApiErrorCode.businessRule,
          detailCode: 'ENROLLMENTS_NOT_PRINTABLE',
          details: {
            'refused': [
              {'enrollmentId': 'e2', 'code': 'ENROLLMENT_NOT_COMPLETED'},
            ],
          },
        ),
      );
      final result = await repo.sheets(['e1', 'e2']);
      expect(
        result.swap().getOrElse(() => throw StateError('succès')),
        const EnrollmentSheetsRefusedFailure(['e2']),
      );
    });

    test('un autre 422 reste tel quel', () async {
      const other = ApiValidationFailure(
        code: ApiErrorCode.validation,
        detailCode: 'DUPLICATE_ENROLLMENT_ID',
      );
      mount(failure: other);
      final result = await repo.sheets(['e1', 'e1']);
      expect(result.swap().getOrElse(() => throw StateError('succès')), other);
    });
  });
}
