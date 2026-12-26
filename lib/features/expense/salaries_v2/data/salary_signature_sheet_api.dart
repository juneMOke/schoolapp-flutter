import 'dart:typed_data';

import 'package:school_app_flutter/features/documents/data/utils/content_disposition_parser.dart';
import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_signature_sheet.dart';

/// La feuille d'émargement, composée par le serveur sur ce qu'il sait versé.
class SalarySignatureSheetApi implements SalarySignatureSheetSource {
  final Dio _dio;
  final Map<String, dynamic> _extras;

  const SalarySignatureSheetApi(this._dio, this._extras);

  @override
  Future<PrintableDocument> sheet(
    String month,
    SalarySheetAmount amount,
  ) async {
    final response = await _dio.get<List<int>>(
      AppConstants.payrollSignatureSheetEndpoint.replaceFirst(
        '{month}',
        Uri.encodeComponent(month),
      ),
      queryParameters: {'amount': amount.wire},
      options: Options(
        extra: _extras,
        responseType: ResponseType.bytes,
        headers: {'Accept': AppConstants.pdfAcceptHeader},
      ),
    );
    final bytes = Uint8List.fromList(response.data ?? const []);
    if (bytes.isEmpty) throw const FormatException('La feuille est vide.');
    return PrintableDocument(
      bytes: bytes,
      fileName:
          ContentDispositionParser.fileName(
            response.headers.value('content-disposition'),
          ) ??
          'emargement-$month.pdf',
    );
  }
}
