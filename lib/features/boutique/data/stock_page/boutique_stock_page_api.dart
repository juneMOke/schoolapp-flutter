import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/features/documents/data/utils/content_disposition_parser.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_local_models.dart';
import 'package:school_app_flutter/features/boutique/data/stock_page/boutique_stock_page_wire.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/article_sheet.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/article_write.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/price_change.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/stock_movement.dart';
import 'package:school_app_flutter/features/recouvrement/data/export_bytes_guard.dart';
import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_students_page.dart';

/// Les routes en ligne de la page Articles et stock (contrat §4). Dio direct :
/// le PDF demande ses en-têtes, et un refus de prix son corps d'erreur.
class BoutiqueStockPageApi {
  final Dio _dio;
  final Map<String, dynamic> _extras;

  const BoutiqueStockPageApi(this._dio, this._extras);

  Options get _options => Options(extra: _extras);

  static String _articlePath(String template, String id) =>
      template.replaceFirst('{id}', Uri.encodeComponent(id));

  Future<List<BoutiqueArticleLocalModel>> articles(
    String academicYearId,
  ) async {
    final response = await _dio.get<Object?>(
      AppConstants.boutiqueArticlesEndpoint,
      queryParameters: {'academicYearId': academicYearId},
      options: _options,
    );
    return BoutiqueStockPageWire.articles(response.data);
  }

  Future<BoutiqueArticleLocalModel> save(ArticleWrite article) async {
    final id = article.id;
    final body = BoutiqueStockPageWire.write(article);
    final response = id == null
        ? await _dio.post<Object?>(
            AppConstants.boutiqueArticlesEndpoint,
            data: body,
            options: _options,
          )
        : await _dio.put<Object?>(
            _articlePath(AppConstants.boutiqueArticleEndpoint, id),
            data: body,
            options: _options,
          );
    return BoutiqueStockPageWire.article(response.data);
  }

  Future<void> retire(String articleId) => _dio.delete<Object?>(
    _articlePath(AppConstants.boutiqueArticleEndpoint, articleId),
    options: _options,
  );

  Future<List<BoutiqueArticleLocalModel>> changePrices(
    String academicYearId,
    List<PriceChange> changes,
  ) async {
    final response = await _dio.put<Object?>(
      AppConstants.boutiquePricesEndpoint,
      data: {
        'academicYearId': academicYearId,
        'changes': [for (final c in changes) BoutiqueStockPageWire.change(c)],
      },
      options: _options,
    );
    return BoutiqueStockPageWire.articles(response.data);
  }

  Future<Map<String, dynamic>> carryOver(String from, String to) async {
    final response = await _dio.post<Map<String, dynamic>>(
      AppConstants.boutiqueCarryOverEndpoint,
      data: {'fromAcademicYearId': from, 'toAcademicYearId': to},
      options: _options,
    );
    return response.data ?? const {};
  }

  Future<ArticleSheet> sheet(String articleId) async {
    final response = await _dio.get<Object?>(
      _articlePath(AppConstants.boutiqueArticleSheetEndpoint, articleId),
      options: _options,
    );
    return BoutiqueStockPageWire.sheet(response.data);
  }

  Future<StockMovementPage> movements(String academicYearId, int page) async {
    final response = await _dio.get<Object?>(
      AppConstants.boutiqueStockMovementsEndpoint,
      queryParameters: {
        'academicYearId': academicYearId,
        'page': page,
        'size': AppConstants.boutiqueStockMovementsPageSize,
      },
      options: _options,
    );
    return BoutiqueStockPageWire.movements(response.data);
  }

  Future<List<String>> suppliers() async {
    final response = await _dio.get<List<dynamic>>(
      AppConstants.boutiqueStockSuppliersEndpoint,
      options: _options,
    );
    return [...?response.data?.whereType<String>()];
  }

  Future<PrintableDocument> catalogPdf(String academicYearId) async {
    final response = await _dio.get<List<int>>(
      AppConstants.boutiqueCatalogPdfEndpoint,
      queryParameters: {'academicYearId': academicYearId},
      options: Options(
        extra: _extras,
        responseType: ResponseType.bytes,
        headers: {'Accept': AppConstants.pdfAcceptHeader},
        receiveTimeout: AppConstants.boutiqueSalesReportTimeout,
      ),
    );
    final bytes = Uint8List.fromList(response.data ?? const []);
    ExportBytesGuard.check(
      bytes,
      response.headers.value(Headers.contentTypeHeader),
      RecoveryExportFormat.pdf,
    );
    return PrintableDocument(
      bytes: bytes,
      fileName:
          ContentDispositionParser.fileName(
            response.headers.value('content-disposition'),
          ) ??
          'catalogue-des-prix.pdf',
    );
  }
}
