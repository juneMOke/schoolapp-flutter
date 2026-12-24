import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_anomaly.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dash_window.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dashboard.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_journal.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_sale_sheet.dart';

typedef ShopExportFile = ({Uint8List bytes, String fileName});

/// Le tableau de bord, son journal et la fiche d'une vente : calculés par le
/// serveur, la dernière photo datée sans réseau.
abstract class ShopDashboardRepository {
  Future<Either<Failure, ShopDashboard>> dashboard(
    String academicYearId,
    ShopPeriod period,
  );

  Future<Either<Failure, ShopJournalPage>> journal(
    String academicYearId,
    ShopDashWindow window,
    ShopJournalFilter filter, {
    required int page,
    required int size,
  });

  /// Ce que « anomalies à vérifier » compte.
  Future<Either<Failure, List<ShopAnomaly>>> anomalies(
    String academicYearId,
    ShopPeriod period,
  );

  /// La sélection affichée, toutes pages ; toujours une ligne par vente.
  Future<Either<Failure, ShopExportFile>> export(
    String academicYearId,
    ShopDashWindow window,
    ShopJournalFilter filter, {
    required bool excel,
  });

  /// Sans réseau, ce que l'appareil sait de la vente.
  Future<Either<Failure, ShopSaleSheet>> sale(String saleId);

  /// En ligne seulement. Rejouée, rend la première annulation.
  Future<Either<Failure, SaleCancellation>> cancel(
    String saleId,
    SaleCancelReason reason,
    String? note,
  );
}
