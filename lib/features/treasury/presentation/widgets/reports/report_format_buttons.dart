import 'package:school_app_flutter/features/treasury/presentation/widgets/reports/report_mini_button.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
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

  /// L'œil « Consulter le rapport », à côté de PDF et Excel (v2.1).
  final bool eye;

  /// Sans réseau, le serveur ne compose rien : les boutons se grisent.
  final bool enabled;

  /// « PDF » et « Excel » écrits sur les boutons (barre de Clôture).
  final bool labelled;

  const ReportFormatButtons({
    super.key,
    required this.reportId,
    required this.title,
    this.eye = false,
    this.enabled = true,
    this.labelled = false,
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
    final enabled = widget.enabled;
    return Wrap(
      spacing: widget.labelled ? AppSpacing.sm : 0,
      runSpacing: AppSpacing.sm,
      children: [
        if (widget.labelled) ...[
          EteeloExportButton.pdf(
            label: l10n.treasuryReportPdf,
            tooltip: l10n.treasuryReportOpenPdf,
            onPressed: enabled ? () => _show(CashReportFormat.pdf) : null,
          ),
          EteeloExportButton.excel(
            label: l10n.treasuryReportExcel,
            tooltip: l10n.treasuryReportOpenExcel,
            onPressed: enabled ? () => _show(CashReportFormat.xlsx) : null,
          ),
        ] else
          for (final format in CashReportFormat.values)
            ReportMiniButton(
              format: format,
              onPressed: enabled ? () => _show(format) : null,
            ),
        if (widget.eye)
          EteeloRowEyeButton(
            tooltip: l10n.treasuryReportConsultEye,
            onPressed: enabled ? () => _show(CashReportFormat.pdf) : null,
          ),
      ],
    );
  }
}
