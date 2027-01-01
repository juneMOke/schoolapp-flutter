import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/features/documents/data/utils/content_disposition_parser.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_slip_source.dart';

/// Le bon de sortie, composé et numéroté par le serveur (contrat §2.1).
class ExpenseSlipApi implements ExpenseSlipSource {
  final Dio _dio;
  final Map<String, dynamic> _extras;

  const ExpenseSlipApi(this._dio, this._extras);

  @override
  Future<PrintableDocument> slip(String expenseId) async {
    final response = await _dio.get<List<int>>(
      AppConstants.expenseDisbursementSlipEndpoint.replaceFirst(
        '{expenseId}',
        Uri.encodeComponent(expenseId),
      ),
      options: Options(
        extra: _extras,
        responseType: ResponseType.bytes,
        headers: {'Accept': AppConstants.pdfAcceptHeader},
      ),
    );
    final bytes = Uint8List.fromList(response.data ?? const []);
    if (bytes.isEmpty) throw const FormatException('Le bon reçu est vide.');
    final number = response.headers.value('x-document-number')?.trim();
    return PrintableDocument(
      bytes: bytes,
      fileName:
          ContentDispositionParser.fileName(
            response.headers.value('content-disposition'),
          ) ??
          'bon-de-sortie.pdf',
      reference: number == null || number.isEmpty ? null : number,
    );
  }
}
