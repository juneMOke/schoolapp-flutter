import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_documents.dart';
import 'package:school_app_flutter/features/documents/data/utils/content_disposition_parser.dart';
import 'package:school_app_flutter/features/recouvrement/data/export_bytes_guard.dart';
import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_students_page.dart';

/// Les routes du palmarès et des fiches centralisatrices, sur Dio — toutes en
/// lecture, en ligne. Les PDF sont composés par le serveur ; chaque appel d'une
/// pièce numérotée consomme un numéro : l'appelant garde les octets.
class ResultatsEditionsApi {
  final Dio _dio;
  final Map<String, dynamic> _extras;

  const ResultatsEditionsApi(this._dio, this._extras);

  static const _pdfMagic = <int>[0x25, 0x50, 0x44, 0x46];

  Future<Map<String, dynamic>> palmares(Map<String, dynamic> query) async {
    final response = await _dio.get<Object?>(
      AppConstants.palmaresEndpoint,
      queryParameters: query,
      options: Options(extra: _extras),
    );
    final data = response.data;
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return data.cast<String, dynamic>();
    throw const FormatException('Réponse du palmarès illisible.');
  }

  /// La grille d'une classe (pièce GN depuis la v1) ; `affichage` dans
  /// [query].
  Future<PrintableDocument> palmaresPdf(Map<String, dynamic> query) =>
      pdfAt(AppConstants.palmaresPdfEndpoint, query, 'grille.pdf');

  Future<Map<String, dynamic>> proclamation(Map<String, dynamic> query) =>
      _json(AppConstants.palmaresProclamationEndpoint, query);

  Future<Map<String, dynamic>> branches(Map<String, dynamic> query) =>
      _json(AppConstants.palmaresBranchesEndpoint, query);

  Future<Map<String, dynamic>> leaders(Map<String, dynamic> query) =>
      _json(AppConstants.palmaresLeadersEndpoint, query);

  /// ⚠️ Pièce PA : chaque appel consomme un numéro.
  Future<PrintableDocument> proclamationPdf(Map<String, dynamic> query) =>
      pdfAt(
        AppConstants.palmaresProclamationPdfEndpoint,
        query,
        'palmares.pdf',
      );

  /// ⚠️ Pièce PE : chaque appel consomme un numéro.
  Future<PrintableDocument> leadersPdf(Map<String, dynamic> query) =>
      pdfAt(AppConstants.palmaresLeadersPdfEndpoint, query, 'meilleurs.pdf');

  /// ⚠️ Pièce PA : chaque appel consomme un numéro.
  Future<PrintableDocument> branchesPdf(Map<String, dynamic> query) => pdfAt(
    AppConstants.palmaresBranchesPdfEndpoint,
    query,
    'prix-par-branche.pdf',
  );

  /// Un onglet par classe, non numéroté.
  Future<ClassResultsSpreadsheet> proclamationXlsx(
    Map<String, dynamic> query,
  ) async {
    final response = await _dio.get<List<int>>(
      AppConstants.palmaresProclamationXlsxEndpoint,
      queryParameters: query,
      options: Options(
        extra: _extras,
        responseType: ResponseType.bytes,
        headers: {'Accept': AppConstants.xlsxAcceptHeader},
        receiveTimeout: AppConstants.recouvrementRelanceListTimeout,
      ),
    );
    final bytes = Uint8List.fromList(response.data ?? const []);
    ExportBytesGuard.check(
      bytes,
      response.headers.value(Headers.contentTypeHeader),
      RecoveryExportFormat.xlsx,
    );
    return ClassResultsSpreadsheet(
      bytes: bytes,
      fileName:
          ContentDispositionParser.fileName(
            response.headers.value('content-disposition'),
          ) ??
          'palmares.xlsx',
    );
  }

  Future<Map<String, dynamic>> _json(
    String path,
    Map<String, dynamic> query,
  ) async {
    final response = await _dio.get<Object?>(
      path,
      queryParameters: query,
      options: Options(extra: _extras),
    );
    final data = response.data;
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return data.cast<String, dynamic>();
    throw const FormatException('Réponse du palmarès illisible.');
  }

  Future<PrintableDocument> ficheCours(
    String coursId, {
    required bool vierge,
  }) => pdfAt(
    AppConstants.ficheCentralisatriceCoursEndpoint.replaceFirst(
      '{coursId}',
      coursId,
    ),
    {'vierge': vierge},
    'fiche-centralisatrice.pdf',
  );

  Future<PrintableDocument> ficheEtape(
    String classroomId, {
    required String colonneId,
    required bool examen,
  }) => pdfAt(
    AppConstants.ficheEtapeEndpoint.replaceFirst('{classroomId}', classroomId),
    {examen ? 'periodeScolaireId' : 'sousPeriodeId': colonneId},
    'fiche-etape.pdf',
  );

  Future<PrintableDocument> fichesClasse(
    String classroomId, {
    required bool vierge,
  }) => pdfAt(
    AppConstants.fichesCentralisatricesClasseEndpoint.replaceFirst(
      '{classroomId}',
      classroomId,
    ),
    {'vierge': vierge},
    'fiches-centralisatrices.pdf',
  );

  /// Un PDF du module Résultats composé par le serveur, vérifié, avec son
  /// numéro de pièce (`X-Document-Number`) quand il en porte un.
  Future<PrintableDocument> pdfAt(
    String path,
    Map<String, dynamic> query,
    String fallbackName,
  ) async {
    final response = await _dio.get<List<int>>(
      path,
      queryParameters: query,
      options: Options(
        extra: _extras,
        responseType: ResponseType.bytes,
        headers: {'Accept': AppConstants.pdfAcceptHeader},
        // Le serveur compose en mémoire avant d'émettre.
        receiveTimeout: AppConstants.recouvrementRelanceListTimeout,
      ),
    );
    final bytes = Uint8List.fromList(response.data ?? const []);
    _check(bytes, response.headers.value(Headers.contentTypeHeader));
    return PrintableDocument(
      bytes: bytes,
      fileName:
          ContentDispositionParser.fileName(
            response.headers.value('content-disposition'),
          ) ??
          fallbackName,
      reference: response.headers.value('x-document-number'),
    );
  }

  /// Un 200 ne suffit pas : un portail captif répond 200 avec du HTML.
  static void _check(Uint8List bytes, String? contentType) {
    final type = contentType?.toLowerCase() ?? '';
    final magic =
        bytes.length >= _pdfMagic.length &&
        _pdfMagic.asMap().entries.every((e) => bytes[e.key] == e.value);
    if (!type.contains(AppConstants.pdfContentType) || !magic) {
      throw const FormatException('Le document reçu est illisible.');
    }
  }
}
