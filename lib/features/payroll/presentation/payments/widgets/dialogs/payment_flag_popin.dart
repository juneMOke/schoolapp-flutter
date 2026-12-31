import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_settings.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/dialogs/payment_reason_popin.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

typedef PaymentFlagChoice = ({String code, String? note});

/// Signaler une déclaration (R16) : un motif de la liste de l'école, et une
/// précision libre.
class PaymentFlagPopin extends StatefulWidget {
  final String reference;
  final List<PayrollChoice> reasons;

  /// Le signalement en place, quand on le modifie.
  final String? code;
  final String? note;

  const PaymentFlagPopin({
    super.key,
    required this.reference,
    required this.reasons,
    this.code,
    this.note,
  });

  static Future<PaymentFlagChoice?> show(
    BuildContext context,
    PaymentFlagPopin popin,
  ) => showKubaPopin<PaymentFlagChoice>(context, popin);

  @override
  State<PaymentFlagPopin> createState() => _PaymentFlagPopinState();
}

class _PaymentFlagPopinState extends State<PaymentFlagPopin> {
  late String? _code = widget.reasons.any((r) => r.code == widget.code)
      ? widget.code
      : null;
  late final _note = TextEditingController(text: widget.note ?? '');

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  bool get _ready =>
      _code != null && _note.text.trim().length <= PaymentReasonPopin.maxLength;

  void _confirm() {
    final note = _note.text.trim();
    Navigator.of(context).pop((code: _code!, note: note.isEmpty ? null : note));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return KubaPopin(
      overtitle: l10n.payrollPaymentsFlagTitle,
      title: widget.reference,
      width: AppDimensions.payReasonWidth,
      onSubmit: _ready ? _confirm : null,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Text(
            widget.reasons.isEmpty
                ? l10n.payrollPaymentsFlagNoReason
                : l10n.payrollPaymentsFlagBody,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          RadioGroup<String>(
            groupValue: _code,
            onChanged: (code) => setState(() => _code = code),
            child: Column(
              spacing: AppSpacing.sm,
              children: [for (final reason in widget.reasons) _choice(reason)],
            ),
          ),
          EteeloTextInput(
            controller: _note,
            label: l10n.payrollPaymentsFlagNote,
            placeholder: l10n.payrollPaymentsFlagNoteHint,
            maxLines: 3,
            minLines: 1,
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      actions: [
        KubaButton(
          label: l10n.payrollPaymentsCancel,
          tone: KubaButtonTone.outline,
          onPressed: () => Navigator.of(context).pop(),
        ),
        KubaButton(
          label: l10n.payrollPaymentsActionFlag,
          icon: Icons.warning_amber_rounded,
          onPressed: _ready ? _confirm : null,
        ),
      ],
    );
  }

  Widget _choice(PayrollChoice reason) {
    final selected = reason.code == _code;
    return Material(
      color: selected ? AppColors.gestureDangerSoft : AppColors.surfaceRaised,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.brMd,
        side: BorderSide(color: selected ? AppColors.error : AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: RadioListTile<String>(
        value: reason.code,
        activeColor: AppColors.error,
        title: Text(
          reason.label,
          style: AppTypography.labelLarge.copyWith(
            color: selected ? AppColors.error : AppColors.financeInk,
          ),
        ),
      ),
    );
  }
}
