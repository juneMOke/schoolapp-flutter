import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/online_guard.dart';
import 'package:school_app_flutter/features/fees_dashboard/data/fees_dashboard_api.dart';
import 'package:school_app_flutter/features/fees_dashboard/data/fees_dashboard_wire.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_dashboard.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_payments_filter.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_payments_page.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/repositories/fees_dashboard_repository.dart';
import 'package:school_app_flutter/features/finance/domain/entities/finance_till/till_window.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';

/// Le fil est lu en entités **ici**, jamais dans un BLoC (règle 3). Une
/// réponse illisible devient un échec : un tableau à zéro ferait croire que
/// rien n'a été perçu.
class FeesDashboardRepositoryImpl implements FeesDashboardRepository {
  final FeesDashboardApi _api;

  const FeesDashboardRepositoryImpl(this._api);

  /// Les paramètres de période, identiques à ceux de `/till`.
  static Map<String, dynamic> windowParameters(TillWindow window) => {
    'period': window.apiPeriod,
    'from': ?window.apiFrom,
    'to': ?window.apiTo,
  };

  @override
  Future<Either<Failure, FeesDashboard>> dashboard(TillWindow window) =>
      guardOnline(
        () async => _decode(
          await _api.dashboard(windowParameters(window)),
          FeesDashboardWire.dashboard,
        ),
      );

  @override
  Future<Either<Failure, FeesPaymentsPage>> payments(
    TillWindow window,
    FeesPaymentsFilter filter, {
    required int page,
    required int size,
  }) => guardOnline(
    () async => _decode(
      await _api.payments({
        ...windowParameters(window),
        ...filter.toQueryParameters(),
        'page': page,
        'size': size,
      }),
      FeesDashboardWire.paymentsPage,
    ),
  );

  @override
  Future<Either<Failure, CashReportFile>> export(
    TillWindow window,
    FeesPaymentsFilter filter,
    CashReportFormat format,
  ) => guardOnline(
    () => _api.export({
      ...windowParameters(window),
      ...filter.toQueryParameters(),
    }, format),
  );

  /// Un champ obligatoire manquant lève une `TypeError` dans le décodage :
  /// elle devient une `FormatException`, que `guardOnline` rend en échec
  /// serveur lisible plutôt qu'en texte technique de Dart.
  static T _decode<T>(Object? raw, T Function(Object? raw) read) {
    try {
      return read(raw);
    } on TypeError {
      throw const FormatException('Réponse des frais scolaires illisible.');
    }
  }
}
