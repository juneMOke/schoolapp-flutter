import 'package:school_app_flutter/core/components/buttons/eteelo_export_button.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/cash_report_opener.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les deux boutons d'un rapport (A5, B6) : PDF et Excel, le bouton
/// d'export commun ([EteeloExportButton]).
class ReportFormatButtons extends StatefulWidget {
  /// L'id du rapport (`RJ-20261022`…), qui est aussi sa référence imprimée.
  final String reportId;

  /// Le titre de la visionneuse.
  final String title;

  const ReportFormatButtons({
    super.key,
    required this.reportId,
    required this.title,
  });

  @override
  State<ReportFormatButtons> createState() => _ReportFormatButtonsState();
}

class _ReportFormatButtonsState extends State<ReportFormatButtons> {
  /// La visionneuse est ouverte : un second appui n'en ouvre pas une autre.
  var _open = false;

  Future<void> _show(CashReportFormat format) async {
    if (_open) return;
    _open = true;
    await openCashReport(
      context,
      id: widget.reportId,
      title: widget.title,
      format: format,
    );
    _open = false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        EteeloExportButton.pdf(
          tooltip: l10n.treasuryReportOpenPdf,
          onPressed: () => _show(CashReportFormat.pdf),
        ),
        EteeloExportButton.excel(
          tooltip: l10n.treasuryReportOpenExcel,
          onPressed: () => _show(CashReportFormat.xlsx),
        ),
      ],
    );
  }
}
