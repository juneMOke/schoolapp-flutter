import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_settings.dart';
import 'package:school_app_flutter/features/payroll/domain/services/settings/payroll_choice_list.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Écrire un choix d'une liste de l'école. Rend le libellé, ou rien ; la
/// liste, elle, ne s'enregistre qu'avec le barème.
class PayrollChoicePopin extends StatefulWidget {
  final String overtitle;
  final String title;
  final List<PayrollChoice> choices;
  final PayrollChoice? renaming;

  const PayrollChoicePopin({
    super.key,
    required this.overtitle,
    required this.title,
    required this.choices,
    this.renaming,
  });

  static Future<String?> show(BuildContext context, PayrollChoicePopin popin) =>
      showKubaPopin<String>(context, popin);

  @override
  State<PayrollChoicePopin> createState() => _PayrollChoicePopinState();
}

class _PayrollChoicePopinState extends State<PayrollChoicePopin> {
  late final _label = TextEditingController(text: widget.renaming?.label);
  PayrollChoiceError? _error;

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  void _submit() {
    final error = PayrollChoiceList.check(
      widget.choices,
      _label.text,
      renaming: widget.renaming?.code,
    );
    if (error != null) return setState(() => _error = error);
    Navigator.of(context).pop(_label.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return KubaPopin(
      width: AppDimensions.payrollTbPopin,
      overtitle: widget.overtitle,
      title: widget.title,
      onSubmit: _submit,
      body: EteeloTextInput(
        controller: _label,
        label: l10n.payrollCfgChoiceLabel,
        autofocus: true,
        capitalization: EteeloTextCapitalization.sentence,
        onSubmitted: (_) => _submit(),
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        errorText: switch (_error) {
          null => null,
          PayrollChoiceError.required => l10n.payrollCfgChoiceRequired,
          PayrollChoiceError.tooLong => l10n.payrollCfgErrorTooLong(
            PayrollChoiceList.maxLabel,
          ),
          PayrollChoiceError.twice => l10n.payrollCfgChoiceTwice,
          PayrollChoiceError.full => l10n.payrollCfgChoiceLimits(
            PayrollPaymentSettings.maxActiveChoices,
          ),
        },
      ),
      actions: [
        KubaButton(
          label: l10n.payrollCfgCancel,
          tone: KubaButtonTone.outline,
          onPressed: () => Navigator.of(context).pop(),
        ),
        KubaButton(
          label: l10n.payrollCfgConfirm,
          icon: Icons.check_rounded,
          onPressed: _submit,
        ),
      ],
    );
  }
}
