import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/features/sync/data/datasources/sync_plan_api.dart';

class _RecordingAdapter implements HttpClientAdapter {
  Uri? requested;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requested = options.uri;
    return ResponseBody.fromString(
      '{}',
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  // Sans cette déclaration, le serveur prend l'application pour une v1 et tait
  // les flux v2 : stock, mouvements de classe, paiements de paie…
  test(
    'la lecture du plan déclare le catalogue que l’application sait lire',
    () async {
      final adapter = _RecordingAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
        ..httpClientAdapter = adapter;

      await SyncPlanApi(dio).getPlan(const {});

      expect(adapter.requested?.path, '/api/v1/sync/plan');
      expect(adapter.requested?.queryParameters, {
        'catalogVersion': '${AppConstants.syncCatalogVersion}',
      });
    },
  );
}
