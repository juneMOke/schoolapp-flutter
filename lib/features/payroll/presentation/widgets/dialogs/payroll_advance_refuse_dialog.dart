import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Refuser une demande d'avance ou de prêt : le motif, obligatoire, transmis à
/// l'économe. Rend le motif, ou `null`.
class PayrollAdvanceRefuseDialog extends StatefulWidget {
  final String name;
  final String? number;

  const PayrollAdvanceRefuseDialog({
    super.key,
    required this.name,
    required this.number,
  });

  static Future<String?> show(
    BuildContext context,
    PayrollAdvanceRefuseDialog dialog,
  ) => showKubaPopin<String>(context, dialog);

  @override
  State<PayrollAdvanceRefuseDialog> createState() =>
      _PayrollAdvanceRefuseDialogState();
}

class _PayrollAdvanceRefuseDialogState
    extends State<PayrollAdvanceRefuseDialog> {
  final TextEditingController _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  VoidCallback? get _confirm {
    final reason = _reason.text.trim();
    return reason.isEmpty ? null : () => Navigator.of(context).pop(reason);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final number = widget.number;
    return KubaPopin(
      danger: true,
      overtitle: number == null
          ? l10n.payrollLoansTitle
          : l10n.payrollLoansRefuseEyebrow(number),
      title: l10n.payrollLoansRefuseAsk(widget.name),
      onSubmit: _confirm,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          EteeloTextInput(
            controller: _reason,
            label: l10n.payrollReasonLabel,
            required: true,
            keyboardType: EteeloTextInputType.multiline,
            minLines: 3,
            maxLines: 4,
            onChanged: (_) => setState(() {}),
          ),
          Text(
            l10n.payrollAdvanceRefuseHint,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
      actions: [
        KubaButton(
          tone: KubaButtonTone.outline,
          label: l10n.payrollCancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
        KubaButton(
          tone: KubaButtonTone.danger,
          label: l10n.payrollAdvanceRefuseConfirm,
          icon: Icons.cancel_outlined,
          onPressed: _confirm,
        ),
      ],
    );
  }
}
