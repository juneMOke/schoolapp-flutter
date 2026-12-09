import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_form_dialog.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Confirmer la clôture d'une période pour toute l'école (spec §4.9) : ce
/// qu'elle fige, qui peut la défaire, et — s'il reste des élèves sans note —
/// la case « Je clôture quand même » à cocher avant de pouvoir confirmer.
///
/// Rend `true` pour clôturer.
class ResultsCloseDialog extends StatefulWidget {
  final String libelle;
  final String code;
  final int elevesSansNote;
  final int coursSansNote;

  const ResultsCloseDialog({
    super.key,
    required this.libelle,
    required this.code,
    required this.elevesSansNote,
    required this.coursSansNote,
  });

  static Future<bool?> show(BuildContext context, ResultsCloseDialog dialog) =>
      EteeloFormDialog.show<bool>(context, dialog);

  @override
  State<ResultsCloseDialog> createState() => _ResultsCloseDialogState();
}

class _ResultsCloseDialogState extends State<ResultsCloseDialog> {
  bool _acknowledged = false;

  bool get _needsAck => widget.elevesSansNote > 0;

  void _confirm() {
    if (_needsAck && !_acknowledged) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget line(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.spacingS),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: AppDimensions.spacingM + AppDimensions.spacingXS,
            color: AppColors.bleuArdoise,
          ),
          const SizedBox(width: AppDimensions.spacingS),
          Expanded(child: Text(text, style: AppTextStyles.body)),
        ],
      ),
    );
    return EteeloFormDialog(
      onSubmit: _confirm,
      title: l10n.rtbCloseDialogTitle(widget.libelle),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.rtbCloseDialogAfter, style: AppTextStyles.bodyStrong),
          const SizedBox(height: AppDimensions.spacingS),
          line(Icons.edit_off_outlined, l10n.rtbCloseDialogNoEntry),
          line(Icons.format_list_numbered, l10n.rtbCloseDialogRanksFrozen),
          line(Icons.verified_outlined, l10n.rtbCloseDialogBulletins),
          line(Icons.lock_reset, l10n.rtbCloseDialogReopen),
          if (_needsAck) ...[
            const SizedBox(height: AppDimensions.spacingS),
            Container(
              decoration: BoxDecoration(
                color: AppColors.rtbCurrentSoft,
                borderRadius: BorderRadius.circular(
                  AppDimensions.rtbCellRadius,
                ),
                border: Border.all(color: AppColors.rtbCurrentBorder),
              ),
              child: CheckboxListTile(
                value: _acknowledged,
                onChanged: (v) => setState(() => _acknowledged = v ?? false),
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(
                  l10n.rtbCloseDialogAck(widget.elevesSansNote, widget.code),
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.rtbCurrentText,
                  ),
                ),
                subtitle: widget.coursSansNote > 0
                    ? Text(
                        l10n.rtbCloseDialogMissingCourses(widget.coursSansNote),
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.rtbCurrentText,
                        ),
                      )
                    : null,
              ),
            ),
          ] else
            Text(
              l10n.rtbCloseDialogReady,
              style: AppTextStyles.body.copyWith(color: AppColors.rtbUpInk),
            ),
        ],
      ),
      actions: [
        EteeloButton.ghost(
          label: l10n.rtbCancel,
          onPressed: () => Navigator.of(context).pop(),
          fullWidth: false,
        ),
        EteeloButton.primary(
          label: l10n.rtbCloseCode(widget.code),
          icon: Icons.lock_outline,
          onPressed: _needsAck && !_acknowledged ? null : _confirm,
          fullWidth: false,
        ),
      ],
    );
  }
}
