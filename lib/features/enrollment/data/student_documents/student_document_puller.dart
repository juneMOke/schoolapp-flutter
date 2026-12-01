import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/keyset_page.dart';
import 'package:school_app_flutter/core/offline/keyset_pull_runner.dart';
import 'package:school_app_flutter/core/offline/pull_handler.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/encrypted_blob_store.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/student_document_pull_dao.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/student_document_wire.dart';

/// Clé de routage du flux `student.documents` côté client.
const String kStudentDocumentsResource = 'student_documents';

class StudentDocumentPageDto extends ParsedKeysetPage<PulledStudentDocument> {
  StudentDocumentPageDto._(ParsedKeysetPage<PulledStudentDocument> parsed)
    : super(items: parsed.items, page: parsed.page, skipped: parsed.skipped);

  factory StudentDocumentPageDto.fromJson(Map<String, dynamic> json) =>
      StudentDocumentPageDto._(
        ParsedKeysetPage.fromJson(json, PulledStudentDocument.tryParse),
      );
}

/// Descente des pièces jointes de l'école (pièces jointes v2) : métadonnées
/// seules, jamais les octets. Une pierre tombale efface aussi les octets
/// locaux de la pièce.
class StudentDocumentPuller {
  final Dio _dio;
  final KeysetPullRunner _runner;
  final StudentDocumentPullDao _dao;
  final EncryptedBlobStore _store;
  final CurrentUserContext _currentUser;
  final Map<String, dynamic> _requiredAuth;

  const StudentDocumentPuller({
    required Dio dio,
    required KeysetPullRunner runner,
    required StudentDocumentPullDao dao,
    required EncryptedBlobStore store,
    required CurrentUserContext currentUser,
    required Map<String, dynamic> requiredAuth,
  }) : _dio = dio,
       _runner = runner,
       _dao = dao,
       _store = store,
       _currentUser = currentUser,
       _requiredAuth = requiredAuth;

  static const int pageLimit = 500;

  /// Curseur scopé par école, comme les autres flux.
  static String cursorKey(String schoolId) =>
      '$kStudentDocumentsResource@$schoolId';

  Future<Either<Failure, KeysetPullResult>> pull() async {
    final schoolId = _currentUser.schoolId;
    if (schoolId == null || schoolId.isEmpty) {
      return const Left(ServerFailure('Aucune école courante'));
    }
    return _runner.run(
      cursorKey: cursorKey(schoolId),
      label: kStudentDocumentsResource,
      fetch: _fetch,
      apply: (items, nowMs) async {
        final applied = await _dao.applyPulled(
          items,
          schoolId: schoolId,
          nowMs: nowMs,
        );
        for (final id in applied.erased) {
          await _store.delete(id);
        }
        return applied.upserted;
      },
    );
  }

  Future<StudentDocumentPageDto> _fetch(String? cursor) async {
    final response = await _dio.get<Map<String, dynamic>>(
      AppConstants.syncStudentDocumentsFeedEndpoint,
      queryParameters: {'cursor': ?cursor, 'limit': pageLimit},
      options: Options(extra: _requiredAuth),
    );
    return StudentDocumentPageDto.fromJson(response.data ?? const {});
  }
}

/// [PullHandler] du flux `student.documents`, accordé par
/// `student.document.read`.
class StudentDocumentPullHandler implements PullHandler {
  final StudentDocumentPuller _puller;

  const StudentDocumentPullHandler(this._puller);

  @override
  String get resource => kStudentDocumentsResource;

  @override
  List<Perm> get requiredPermissions => const [Perm.studentDocumentRead];

  @override
  bool get isBaseline => false;

  @override
  Future<PullOutcome> pull() async {
    final result = await _puller.pull();
    return result.fold(
      (failure) => PullOutcome.error(failure.toString()),
      (outcome) => outcome.notModified
          ? const PullOutcome.notModified()
          : PullOutcome.updated(
              upserted: outcome.upserted,
              serverTimeMs: outcome.serverTimeMs,
            ),
    );
  }
}
