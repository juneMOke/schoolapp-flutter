import 'dart:convert';
import 'dart:typed_data';

import 'package:school_app_flutter/features/boutique/domain/entities/stock_level.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/api_error_parser.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart'
    show Clock, systemClock;
import 'package:school_app_flutter/features/boutique/data/dash/shop_dash_cache_dao.dart';
import 'package:school_app_flutter/features/boutique/data/dash/shop_dash_wire.dart';
import 'package:school_app_flutter/features/boutique/data/dash/shop_journal_wire.dart';
import 'package:school_app_flutter/features/boutique/data/dash/shop_sale_device_dao.dart';
import 'package:school_app_flutter/features/boutique/data/sync/boutique_stock_sync_models.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/sale_cancel_failure.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_anomaly.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dash_window.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dashboard.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dashboard_repository.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_journal.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_sale_sheet.dart';
import 'package:school_app_flutter/features/boutique/domain/repositories/boutique_stock_repository.dart';
import 'package:school_app_flutter/features/documents/data/utils/content_disposition_parser.dart';

/// Le serveur d'abord ; sans réseau — et seulement alors — la dernière photo
/// de la même question. Un droit retiré ou une panne se voient.
class ShopDashboardRepositoryImpl implements ShopDashboardRepository {
  final Dio _dio;
  final Map<String, dynamic> _extras;
  final ShopDashCacheDao _cache;
  final ShopSaleDeviceDao _device;
  final BoutiqueStockRepository _stock;
  final CurrentUserContext _currentUser;
  final ConnectivityService _connectivity;
  final Clock _now;

  const ShopDashboardRepositoryImpl({
    required Dio dio,
    required Map<String, dynamic> extras,
    required ShopDashCacheDao cache,
    required ShopSaleDeviceDao device,
    required BoutiqueStockRepository stock,
    required CurrentUserContext currentUser,
    required ConnectivityService connectivity,
    Clock now = systemClock,
  }) : _dio = dio,
       _extras = extras,
       _cache = cache,
       _device = device,
       _stock = stock,
       _currentUser = currentUser,
       _connectivity = connectivity,
       _now = now;

  String get _schoolId => _currentUser.schoolId ?? '';

  @override
  Future<Either<Failure, ShopDashboard>> dashboard(
    String academicYearId,
    ShopPeriod period,
  ) => _read(
    academicYearId: academicYearId,
    kind: ShopDashCacheDao.dashboardKind,
    path: AppConstants.shopDashboardEndpoint,
    query: {'academicYearId': academicYearId, 'period': period.wire},
    parse: ShopDashboardWire.parse,
    cached: (value) => value.cached(),
  );

  @override
  Future<Either<Failure, ShopJournalPage>> journal(
    String academicYearId,
    ShopDashWindow window,
    ShopJournalFilter filter, {
    required int page,
    required int size,
  }) => _read(
    academicYearId: academicYearId,
    kind: ShopDashCacheDao.journalKind,
    path: AppConstants.shopSalesEndpoint,
    query: {
      ..._question(academicYearId, window, filter),
      'page': page,
      'size': size,
    },
    parse: (json) => ShopJournalWire.page(json, filter.view),
    cached: (value) => value.cached(),
  );

  @override
  Future<Either<Failure, List<ShopAnomaly>>> anomalies(
    String academicYearId,
    ShopPeriod period,
  ) => _guard(() async {
    final response = await _dio.get<dynamic>(
      AppConstants.shopAnomaliesEndpoint,
      queryParameters: {
        'academicYearId': academicYearId,
        'period': period.wire,
      },
      options: Options(extra: _extras),
    );
    return [
      for (final json in ShopWire.objects(response.data as List))
        ShopAnomaly(
          id: json['id'] as String,
          source: ShopWire.text(json['source']) ?? '',
          type: ShopWire.text(json['type']) ?? '',
          detectedAt: ShopWire.instant(json['detectedAt']),
          saleId: ShopWire.text(json['saleId']),
          appliedInCents: (json['clientPriceInCents'] as num?)?.toInt(),
          expectedInCents: (json['serverPriceInCents'] as num?)?.toInt(),
          currency: ShopWire.text(json['currency']),
          detail: ShopWire.text(json['detail']),
        ),
    ];
  });

  Map<String, dynamic> _question(
    String academicYearId,
    ShopDashWindow window,
    ShopJournalFilter filter,
  ) => {
    'academicYearId': academicYearId,
    ...window.toQuery(),
    ...filter.toQuery(),
  };

  @override
  Future<Either<Failure, ShopExportFile>> export(
    String academicYearId,
    ShopDashWindow window,
    ShopJournalFilter filter, {
    required bool excel,
  }) => _guard(() async {
    final response = await _dio.get<List<int>>(
      excel
          ? AppConstants.shopSalesXlsxEndpoint
          : AppConstants.shopSalesPdfEndpoint,
      queryParameters: _question(academicYearId, window, filter),
      options: Options(
        extra: _extras,
        responseType: ResponseType.bytes,
        headers: {
          'Accept': excel
              ? AppConstants.xlsxAcceptHeader
              : AppConstants.pdfAcceptHeader,
        },
        receiveTimeout: AppConstants.shopExportTimeout,
      ),
    );
    final bytes = Uint8List.fromList(response.data ?? const []);
    // Un portail captif répond 200 avec du HTML : `%PDF` ou `PK` (Excel).
    final magic = excel ? 'PK' : '%PDF';
    if (bytes.length < magic.length ||
        String.fromCharCodes(bytes.take(magic.length)) != magic) {
      throw const FormatException('Le document reçu est illisible.');
    }
    return (
      bytes: bytes,
      fileName:
          ContentDispositionParser.fileName(
            response.headers.value('content-disposition'),
          ) ??
          'ventes-boutique.${excel ? 'xlsx' : 'pdf'}',
    );
  });

  @override
  Future<Either<Failure, ShopSaleSheet>> sale(String saleId) async {
    final device = await _onDevice(saleId);
    if (await _connectivity.isOnline()) {
      final served = await _guard(() async {
        final response = await _dio.get<dynamic>(
          AppConstants.shopSaleEndpoint(saleId),
          options: Options(extra: _extras),
        );
        return ShopJournalWire.sheet(response.data as Json);
      });
      final failure = served.fold((f) => f, (_) => null);
      if (failure is! NetworkFailure) {
        final queued = device == null
            ? await _device.queued(saleId)
            : const <String, int>{};
        return served.map(
          (sheet) => _withPending(sheet, device?.sheet, queued),
        );
      }
    }
    return device == null
        ? const Left(NetworkFailure('Vente absente de cet appareil.'))
        : Right(await _withShelf(device));
  }

  Future<ShopSaleOnDevice?> _onDevice(String saleId) async {
    try {
      return await _device.read(schoolId: _schoolId, saleId: saleId);
    } catch (_) {
      return null;
    }
  }

  /// Une remise faite ici et pas encore partie : le serveur ne la connaît pas,
  /// la reproposer la ferait deux fois.
  ShopSaleSheet _withPending(
    ShopSaleSheet served,
    ShopSaleSheet? device,
    Map<String, int> queued,
  ) {
    final local = {
      for (final line in device?.lines ?? const <ShopSheetLine>[])
        line.id: (remaining: line.remaining, deliveredAt: line.deliveredAt),
      if (device == null)
        for (final line in served.lines)
          if (queued[line.id] case final count?)
            line.id: (
              remaining: (line.remaining - count).clamp(0, line.remaining),
              deliveredAt: line.deliveredAt,
            ),
    };
    return served.copyWith(
      lines: [
        for (final line in served.lines)
          if (local[line.id] case final mine?
              when mine.remaining < line.remaining)
            line.copyWith(
              remaining: mine.remaining,
              // Le rayon du serveur compte encore ce qui part d'ici.
              deliverableQuantity:
                  (line.deliverableQuantity - line.remaining + mine.remaining)
                      .clamp(0, mine.remaining),
              deliveredAt: mine.deliveredAt,
            )
          else
            line,
      ],
    );
  }

  /// Un article jamais compté se remet, comme au serveur.
  static int _shelfOf(StockLevel? level, int remaining) =>
      level == null || !level.opened
      ? remaining
      : level.onHand.clamp(0, remaining);

  /// Sans réseau, c'est le rayon connu de l'appareil qui permet de remettre.
  Future<ShopSaleSheet> _withShelf(ShopSaleOnDevice device) async {
    final sheet = device.sheet;
    if (sheet.isCancelled) return sheet;
    final stock = (await _stock.levels()).fold((_) => null, (value) => value);
    if (stock == null) return sheet;
    return sheet.copyWith(
      lines: [
        for (final line in sheet.lines)
          line.copyWith(
            deliverableQuantity: _shelfOf(
              stock.levels[(device.products[line.id], line.size)],
              line.remaining,
            ),
          ),
      ],
    );
  }

  @override
  Future<Either<Failure, SaleCancellation>> cancel(
    String saleId,
    SaleCancelReason reason,
    String? note,
  ) async {
    final Json body;
    final SaleCancellation cancellation;
    try {
      final response = await _dio.post<dynamic>(
        AppConstants.shopSaleCancelEndpoint(saleId),
        data: {'reasonCode': reason.wire, 'note': note},
        options: Options(extra: _extras),
      );
      body = response.data as Json;
      cancellation = ShopJournalWire.cancellation(body);
    } on DioException catch (e) {
      final refusal = SaleCancelRefusal.fromWire(
        ApiErrorParser.detailCodeOf(e.response),
      );
      return Left(
        refusal == null
            ? ApiErrorParser.failureOf(e)
            : SaleCancelFailure(refusal),
      );
    } catch (_) {
      return const Left(ServerFailure('Réponse de la boutique illisible.'));
    }
    try {
      await _device.markCancelled(
        schoolId: _schoolId,
        saleId: saleId,
        cancellation: cancellation,
        levels: StockLevelDto.listOf(body['stockLevels']),
        nowMs: _now(),
      );
    } catch (_) {
      // Le serveur a annulé : la synchronisation descendra le reste.
    }
    return Right(cancellation);
  }

  Future<Either<Failure, T>> _read<T>({
    required String academicYearId,
    required String kind,
    required String path,
    required Map<String, dynamic> query,
    required T Function(Json json) parse,
    required T Function(T value) cached,
  }) async {
    final question = _key(query);
    Future<Either<Failure, T>> offline(Failure failure) async {
      try {
        final photo = await _cache.read(
          schoolId: _schoolId,
          academicYearId: academicYearId,
          kind: kind,
        );
        if (photo == null || photo.question != question) return Left(failure);
        return Right(cached(parse(photo.response)));
      } catch (_) {
        return Left(failure);
      }
    }

    // Pré-garde, pas verdict : une radio allumée ne prouve pas le réseau.
    if (!await _connectivity.isOnline()) {
      return offline(const NetworkFailure('Aucune connexion.'));
    }
    final read = await _guard(() async {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: query,
        options: Options(extra: _extras),
      );
      final json = response.data as Json;
      return (json, parse(json));
    });
    return read.fold(
      (failure) async =>
          failure is NetworkFailure ? offline(failure) : Left(failure),
      (both) async {
        try {
          await _cache.write(
            schoolId: _schoolId,
            academicYearId: academicYearId,
            kind: kind,
            question: question,
            response: both.$1,
            at: DateTime.fromMillisecondsSinceEpoch(_now()),
          );
        } catch (_) {
          // La photo est un confort : son échec ne coûte pas l'écran.
        }
        return Right(both.$2);
      },
    );
  }

  static Future<Either<Failure, T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Right(await call());
    } on DioException catch (e) {
      return Left(ApiErrorParser.failureOf(e));
    } catch (_) {
      return const Left(ServerFailure('Réponse de la boutique illisible.'));
    }
  }

  /// La question, clés triées.
  static String _key(Map<String, dynamic> query) {
    final keys = query.keys.toList()..sort();
    return jsonEncode({for (final key in keys) key: '${query[key]}'});
  }
}
