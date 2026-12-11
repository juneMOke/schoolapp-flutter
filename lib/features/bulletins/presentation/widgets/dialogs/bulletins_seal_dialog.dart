import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_card_dialog.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletins_preparation.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/panels/bulletins_prep_missing.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Confirmer le scellement des bulletins d'une classe (spec B9) : ce qu'il
/// fige, et — s'il reste des bulletins incomplets — la liste des cours et
/// « Je scelle quand même », à cocher : une note manquante compte 0.
///
/// Rend `true` pour sceller.
class BulletinsSealDialog extends StatefulWidget {
  final String classe;
  final String etape;
  final int total;
  final BulletinsPreparation? preparation;

  const BulletinsSealDialog({
    super.key,
    required this.classe,
    required this.etape,
    required this.total,
    required this.preparation,
  });

  static Future<bool?> show(BuildContext context, BulletinsSealDialog dialog) =>
      EteeloCardDialog.show<bool>(context, dialog);

  @override
  State<BulletinsSealDialog> createState() => _BulletinsSealDialogState();
}

class _BulletinsSealDialogState extends State<BulletinsSealDialog> {
  bool _acknowledged = false;

  int get _incomplets => widget.preparation?.bulletinsIncomplets ?? 0;
  bool get _needsAck => _incomplets > 0;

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
    final p = widget.preparation;
    return EteeloCardDialog(
      onSubmit: _needsAck && !_acknowledged ? null : _confirm,
      eyebrow: l10n.bulletinsSealEyebrow(widget.classe),
      title: l10n.bulletinsSealTitle(widget.etape),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.bulletinsSealAfter, style: AppTextStyles.bodyStrong),
          const SizedBox(height: AppDimensions.spacingS),
          line(Icons.tag, l10n.bulletinsSealNumbered),
          line(Icons.edit_off_outlined, l10n.bulletinsSealFrozen),
          line(Icons.qr_code_2, l10n.bulletinsSealQr),
          line(Icons.lock_reset, l10n.bulletinsSealReopen),
          if (_needsAck && p != null) ...[
            const SizedBox(height: AppDimensions.spacingS),
            Container(
              padding: const EdgeInsets.all(AppDimensions.spacingM),
              decoration: BoxDecoration(
                color: AppColors.rtbCurrentSoft,
                borderRadius: BorderRadius.circular(
                  AppDimensions.rtbCellRadius,
                ),
                border: Border.all(color: AppColors.rtbCurrentBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        size: AppDimensions.detailMiniIconSize,
                        color: AppColors.warningInk,
                      ),
                      const SizedBox(width: AppDimensions.spacingXS),
                      Expanded(
                        child: Text(
                          l10n.bulletinsSealIncomplete(_incomplets),
                          style: AppTextStyles.bodyStrong.copyWith(
                            color: AppColors.rtbCurrentText,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.spacingXS),
                  for (final c in p.parCours)
                    Text(
                      '· ${BulletinsPrepMissing.coursLabel(l10n, c)}',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.rtbCurrentText,
                      ),
                    ),
                  if (p.elevesSansNote > 0)
                    Text(
                      '· ${l10n.bulletinsPrepNoGrade(p.elevesSansNote)}',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.rtbDownInk,
                      ),
                    ),
                  const SizedBox(height: AppDimensions.spacingS),
                  CheckboxListTile(
                    value: _acknowledged,
                    contentPadding: EdgeInsets.zero,
                    onChanged: (v) =>
                        setState(() => _acknowledged = v ?? false),
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(
                      l10n.bulletinsSealAck,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.rtbCurrentText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
      actions: [
        EteeloButton.ghost(
          label: l10n.bulletinsCancel,
          onPressed: () => Navigator.of(context).pop(),
          fullWidth: false,
        ),
        EteeloButton.primary(
          label: l10n.bulletinsSealConfirm(widget.total),
          icon: Icons.lock_outline,
          onPressed: _needsAck && !_acknowledged ? null : _confirm,
          fullWidth: false,
        ),
      ],
    );
  }
}
