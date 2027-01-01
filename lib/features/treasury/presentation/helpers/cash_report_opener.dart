import 'package:dartz/dartz.dart' show Either;
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/components/documents/reader/reader_window.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/features/treasury/domain/repositories/treasury_reports_repository.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/reports/cash_report_viewer.dart';

/// Ouvre un rapport de caisse dans le lecteur commun des Finances (A6), sur le format
/// demandé ; la bascule PDF | Excel y passe à l'autre. Utilisé par les
/// boutons de format (A5, B6) et par le clic sur un point de courbe (A4, R7).
///
/// [patient] : le rapport s'est ouvert tout seul ; si le serveur en compose
/// déjà un autre (429), on attend son tour sans le dire.
Future<void> openCashReport(
  BuildContext context, {
  required String id,
  required String title,
  required CashReportFormat format,
  bool patient = false,
}) {
  final repository = GetIt.instance<TreasuryReportsRepository>();
  return showReaderWindow(
    context,
    (_) => CashReportViewer(
      reportId: id,
      title: title,
      initialFormat: format,
      repository: repository,
      reader: true,
      loader: patient ? (format) => _patiently(repository, id, format) : null,
    ),
  );
}

Future<Either<Failure, CashReportFile>> _patiently(
  TreasuryReportsRepository repository,
  String id,
  CashReportFormat format,
) async {
  var result = await repository.file(id, format);
  for (var tries = 1; tries < 5; tries++) {
    final busy = result.fold(
      (failure) => failure is TooManyRequestsFailure,
      (_) => false,
    );
    if (!busy) return result;
    await Future<void>.delayed(AppMotion.treasuryReportRetry);
    result = await repository.file(id, format);
  }
  return result;
}
