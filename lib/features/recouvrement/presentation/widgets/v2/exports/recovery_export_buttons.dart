import 'package:school_app_flutter/core/components/buttons/eteelo_export_button.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_question.dart';
import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_students_page.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/pages/v2/recovery_dashboard_actions.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les deux boutons d'export du tableau de bord (I12, O3) : PDF (rouge) et
/// Excel (vert), aux jetons des rapports de la Trésorerie — hauteur 36 à
/// l'œil, 48 au doigt.
///
/// Ils ouvrent la visionneuse sur [query] (la recherche ne restreint pas
/// l'export, Q5). Inactifs quand [enabled] est faux, avec [disabledReason]
/// en info-bulle (hors ligne, onglet vide).
class RecoveryExportButtons extends StatelessWidget {
  final RecoveryStudentsQuery query;

  /// Le titre R10 de la liste, repris par la visionneuse.
  final String title;
  final bool enabled;
  final String? disabledReason;

  const RecoveryExportButtons({
    super.key,
    required this.query,
    required this.title,
    this.enabled = true,
    this.disabledReason,
  });

  @override
  Widget build(BuildContext context) => RecoveryFormatButtons(
    enabled: enabled,
    disabledReason: disabledReason,
    onSelected: (format) =>
        openRecoveryExport(context, query: query, format: format, title: title),
  );
}

/// L'apparence des deux boutons PDF · Excel, sans l'ouverture : [onSelected]
/// reçoit le format et rend la main quand la visionneuse se ferme. Un second
/// appui pendant qu'elle est ouverte n'en ouvre pas une autre (I19).
class RecoveryFormatButtons extends StatefulWidget {
  final Future<void> Function(RecoveryExportFormat format) onSelected;
  final bool enabled;
  final String? disabledReason;

  const RecoveryFormatButtons({
    super.key,
    required this.onSelected,
    this.enabled = true,
    this.disabledReason,
  });

  @override
  State<RecoveryFormatButtons> createState() => _RecoveryFormatButtonsState();
}

class _RecoveryFormatButtonsState extends State<RecoveryFormatButtons> {
  /// La visionneuse est ouverte : un second appui n'en ouvre pas une autre.
  var _open = false;

  Future<void> _show(RecoveryExportFormat format) async {
    if (_open) return;
    _open = true;
    try {
      await widget.onSelected(format);
    } finally {
      _open = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final reason = widget.enabled ? null : widget.disabledReason;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        EteeloExportButton.pdf(
          tooltip: reason ?? l10n.treasuryReportOpenPdf,
          onPressed: widget.enabled
              ? () => _show(RecoveryExportFormat.pdf)
              : null,
        ),
        EteeloExportButton.excel(
          tooltip: reason ?? l10n.treasuryReportOpenExcel,
          onPressed: widget.enabled
              ? () => _show(RecoveryExportFormat.xlsx)
              : null,
        ),
      ],
    );
  }
}
