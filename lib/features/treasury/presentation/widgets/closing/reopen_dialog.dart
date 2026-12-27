import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_closure.dart';
import 'package:school_app_flutter/features/treasury/domain/services/cash_closing_rules.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_format.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_tones.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_failure_note.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_note.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Rouvrir la clôture du jour (R20, promoteur) : un motif obligatoire. Rend
/// `true` si la journée est rouverte.
Future<bool> showReopenDialog(
  BuildContext context, {
  required String registerName,
  required CashClosure closure,
  required Future<Failure?> Function(String reason) onReopen,
}) async =>
    await showKubaPopin<bool>(
      context,
      _ReopenDialog(
        registerName: registerName,
        closure: closure,
        onReopen: onReopen,
      ),
    ) ??
    false;

class _ReopenDialog extends StatefulWidget {
  final String registerName;
  final CashClosure closure;
  final Future<Failure?> Function(String reason) onReopen;

  const _ReopenDialog({
    required this.registerName,
    required this.closure,
    required this.onReopen,
  });

  @override
  State<_ReopenDialog> createState() => _ReopenDialogState();
}

class _ReopenDialogState extends State<_ReopenDialog> {
  final _reason = TextEditingController();
  var _saving = false;
  var _showErrors = false;
  Failure? _failure;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  bool get _valid =>
      _reason.text.trim().length >= CashClosingRules.minJustificationLength;

  Future<void> _submit() async {
    if (_saving) return;
    if (!_valid) {
      setState(() => _showErrors = true);
      return;
    }
    setState(() {
      _saving = true;
      _failure = null;
    });
    final failure = await widget.onReopen(_reason.text);
    if (!mounted) return;
    if (failure == null) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _saving = false;
      _failure = failure;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final failure = _failure;
    final VoidCallback? submit = _saving || !_valid ? null : _submit;
    final closure = widget.closure;
    return KubaPopin(
      overtitle: l10n.treasuryReopenEyebrow(closure.cashDay),
      title: l10n.treasuryReopenTitle(widget.registerName),
      width: AppDimensions.treasuryRegisterModalMaxWidth,
      locked: _saving,
      onSubmit: submit,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TreasuryNote(
            icon: Icons.info_outline,
            tone: TreasuryTones.pending,
            text: l10n.treasuryReopenHint(
              TreasuryFormat.time(closure.closedAt),
              closure.closedByName,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          EteeloTextInput(
            controller: _reason,
            label: l10n.treasuryReopenReason,
            placeholder: l10n.treasuryReopenReasonHint,
            keyboardType: EteeloTextInputType.multiline,
            minLines: 1,
            maxLines: 3,
            required: true,
            autofocus: true,
            enabled: !_saving,
            errorText: _showErrors && !_valid
                ? l10n.treasuryAdjustReasonShort
                : null,
            onChanged: (_) => setState(() {}),
          ),
          if (failure != null) ...[
            const SizedBox(height: AppSpacing.md),
            TreasuryFailureNote(failure: failure),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.treasuryCancel),
        ),
        KubaButton(
          label: l10n.treasuryReopenSave,
          icon: Icons.restart_alt,
          busy: _saving,
          onPressed: submit,
        ),
      ],
    );
  }
}
