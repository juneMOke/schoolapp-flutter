import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un geste qui demande un motif (refuser, clôturer, annuler un versement,
/// rouvrir un mois). Rend le motif, ou `null`.
class PaymentReasonPopin extends StatefulWidget {
  final String overtitle;
  final String title;
  final String? body;
  final String field;
  final String? hint;
  final String confirm;
  final IconData icon;
  final bool danger;

  const PaymentReasonPopin({
    super.key,
    required this.overtitle,
    required this.title,
    required this.field,
    required this.confirm,
    required this.icon,
    this.body,
    this.hint,
    this.danger = false,
  });

  /// Les bornes du serveur (contrat §1.3).
  static const int minLength = 4;
  static const int maxLength = 500;

  static Future<String?> show(BuildContext context, PaymentReasonPopin popin) =>
      showKubaPopin<String>(context, popin);

  @override
  State<PaymentReasonPopin> createState() => _PaymentReasonPopinState();
}

class _PaymentReasonPopinState extends State<PaymentReasonPopin> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  String get _text => _reason.text.trim();

  bool get _ready =>
      _text.length >= PaymentReasonPopin.minLength &&
      _text.length <= PaymentReasonPopin.maxLength;

  void _confirm() => Navigator.of(context).pop(_text);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return KubaPopin(
      overtitle: widget.overtitle,
      title: widget.title,
      width: AppDimensions.payReasonWidth,
      danger: widget.danger,
      unsaved: _text.isNotEmpty,
      onSubmit: _ready ? _confirm : null,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          if (widget.body case final body?)
            Text(
              body,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          EteeloTextInput(
            controller: _reason,
            label: widget.field,
            placeholder: widget.hint,
            required: true,
            minLines: 2,
            maxLines: 4,
            errorText: _text.length > PaymentReasonPopin.maxLength
                ? l10n.payrollPaymentsRuleReason
                : null,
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
          label: widget.confirm,
          icon: widget.icon,
          tone: widget.danger ? KubaButtonTone.danger : KubaButtonTone.primary,
          onPressed: _ready ? _confirm : null,
        ),
      ],
    );
  }
}
