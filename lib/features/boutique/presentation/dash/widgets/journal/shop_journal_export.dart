import 'package:dartz/dartz.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/documents/reader/reader_window.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/error/report_line_cap.dart';
import 'package:school_app_flutter/core/widgets/eteelo_error_result.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dashboard_repository.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/states/shop_results_error_state.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/reports/cash_report_viewer.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le rapport s'ouvre à l'écran, prêt à imprimer ; PDF et Excel
/// s'enregistrent.
enum ShopExport { report, pdf, excel }

typedef ShopExportLoader =
    Future<Either<Failure, ShopExportFile>> Function({required bool excel});

/// Le fichier du serveur, sur la sélection affichée (R9, règle 14). `true`
/// s'il est arrivé.
Future<bool> openShopExport(
  BuildContext context, {
  required ShopExport export,
  required ShopExportLoader load,
}) => export == ShopExport.report
    ? _report(context, load)
    : _save(context, load, excel: export == ShopExport.excel);

Future<bool> _report(BuildContext context, ShopExportLoader load) async {
  var ready = false;
  await showReaderWindow(context, (dialogContext) {
    final l10n = AppLocalizations.of(dialogContext)!;
    return CashReportViewer(
      reader: true,
      singleFormat: true,
      reportId: l10n.shopDashTitle,
      title: l10n.shopJournalReport,
      initialFormat: CashReportFormat.pdf,
      subtitleBuilder: (_) => l10n.shopDashTitle,
      errorBuilder: (failure, retry) =>
          ShopExportErrorState(failure: failure, onRetry: retry),
      loader: (format) async {
        final file = await load(excel: false);
        ready = ready || file.isRight();
        return file.map(
          (f) => CashReportFile(
            bytes: f.bytes,
            fileName: f.fileName,
            format: format,
          ),
        );
      },
    );
  });
  return ready;
}

Future<bool> _save(
  BuildContext context,
  ShopExportLoader load, {
  required bool excel,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.maybeOf(context);
  void say(String text) =>
      messenger?.showSnackBar(SnackBar(content: Text(text)));
  final result = await load(excel: excel);
  return result.fold(
    (failure) async {
      say(_reason(failure, l10n) ?? l10n.shopJournalSaveFailed);
      return false;
    },
    (file) async {
      try {
        final path = await FilePicker.saveFile(
          fileName: file.fileName,
          bytes: file.bytes,
        );
        // Le web télécharge sans rendre de chemin ; ailleurs, `null` est un
        // renoncement.
        if (path == null && !kIsWeb) return false;
        say(l10n.shopJournalSaved(file.fileName));
        return true;
      } catch (_) {
        say(l10n.shopJournalSaveFailed);
        return false;
      }
    },
  );
}

/// Les refus que le serveur nomme : trop de lignes, un rendu déjà en cours.
String? _reason(Failure failure, AppLocalizations l10n) {
  final cap = ReportLineCap.of(failure);
  if (cap != null) return l10n.shopJournalTooLarge(cap.lines, cap.cap);
  if (failure case TooManyRequestsFailure(:final retryAfter)) {
    return l10n.finDashExportBusy(
      (retryAfter ?? AppConstants.feesExportRetryFallback).inSeconds,
    );
  }
  return null;
}

class ShopExportErrorState extends StatelessWidget {
  final Failure failure;
  final VoidCallback onRetry;

  const ShopExportErrorState({
    super.key,
    required this.failure,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final reason = _reason(failure, l10n);
    return reason == null
        ? ShopResultsErrorState(failure: failure, onRetry: onRetry)
        : EteeloErrorResult(
            type: EteeloErrorType.unknown,
            title: l10n.finDashExportFailed,
            message: reason,
          );
  }
}
