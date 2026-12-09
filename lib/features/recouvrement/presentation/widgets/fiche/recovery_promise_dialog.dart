import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_form_dialog.dart';
import 'package:school_app_flutter/core/money/amount_input.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_date_input.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/recovery_follow_up_repository_impl.dart';
import 'package:school_app_flutter/features/recouvrement/domain/follow_up/recovery_follow_up.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que la saisie d'une promesse rend.
typedef RecoveryPromiseDraft = ({
  DateTime promisedFor,
  Money? amount,
  String? note,
});

/// Poser ou modifier une promesse de paiement (Recouvrement v3, § 2.2) : la
/// date, et, facultatifs, un montant et une note.
///
/// Le montant ne se propose que dans l'unique devise des frais de l'élève
/// ([currency]) : jamais de conversion, et un élève mixte promet une date.
class RecoveryPromiseDialog extends StatefulWidget {
  /// La promesse vivante à modifier, `null` pour en poser une.
  final PaymentPromise? current;
  final String? currency;

  /// Le jour de l'école : la date ne se propose pas avant lui pour une
  /// promesse neuve.
  final DateTime today;

  const RecoveryPromiseDialog({
    super.key,
    this.current,
    this.currency,
    required this.today,
  });

  static Future<RecoveryPromiseDraft?> show(
    BuildContext context,
    RecoveryPromiseDialog dialog,
  ) => EteeloFormDialog.show<RecoveryPromiseDraft>(context, dialog);

  @override
  State<RecoveryPromiseDialog> createState() => _RecoveryPromiseDialogState();
}

class _RecoveryPromiseDialogState extends State<RecoveryPromiseDialog> {
  late DateTime? _date = widget.current?.promisedFor;
  late final TextEditingController _amount = TextEditingController(
    text: switch (widget.current?.amount) {
      final Money m => MoneyFormat.amountOnly(m, space: ''),
      null => '',
    },
  );
  late final TextEditingController _note = TextEditingController(
    text: widget.current?.note,
  );
  bool _dateMissing = false;
  bool _amountInvalid = false;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _confirm() {
    final date = _date;
    final raw = _amount.text.trim();
    final cents = raw.isEmpty ? null : AmountInput.toCents(raw);
    final currency = widget.currency;
    setState(() {
      _dateMissing = date == null;
      _amountInvalid = raw.isNotEmpty && cents == null;
    });
    if (date == null || _amountInvalid) return;
    final note = _note.text.trim();
    Navigator.of(context).pop((
      promisedFor: date,
      amount: cents == null || currency == null
          ? null
          : Money.parse(cents, currency),
      note: note.isEmpty ? null : note,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currency = widget.currency;
    // Une promesse neuve ne se pose pas pour hier ; une promesse en cours se
    // modifie même passée (§ 2.2).
    final first = widget.current == null
        ? widget.today
        : DateTime(widget.today.year - 1);
    return EteeloFormDialog(
      onSubmit: _confirm,
      title: l10n.recoveryPromiseDialogTitle,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.recoveryPromiseDialogHint,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          EteeloDateInput(
            label: l10n.recoveryPromiseDateLabel,
            value: _date,
            required: true,
            firstDate: first,
            lastDate: DateTime(widget.today.year + 1, 12, 31),
            initialPickerDate: _date ?? widget.today,
            errorText: _dateMissing ? l10n.recoveryPromiseDateRequired : null,
            onChanged: (date) => setState(() {
              _date = date;
              _dateMissing = false;
            }),
          ),
          if (currency != null) ...[
            const SizedBox(height: AppSpacing.md),
            EteeloTextInput(
              controller: _amount,
              label: l10n.recoveryPromiseAmountLabel(currency),
              keyboardType: EteeloTextInputType.number,
              errorText: _amountInvalid
                  ? l10n.recoveryPromiseAmountInvalid
                  : null,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          EteeloTextInput(
            controller: _note,
            label: l10n.recoveryPromiseNoteLabel,
            keyboardType: EteeloTextInputType.multiline,
            minLines: 2,
            maxLines: 3,
            inputFormatters: [
              LengthLimitingTextInputFormatter(
                RecoveryFollowUpRepositoryImpl.reasonMaxLength,
              ),
            ],
          ),
        ],
      ),
      actions: [
        EteeloButton.ghost(
          label: l10n.cancel,
          onPressed: () => Navigator.of(context).pop(),
          fullWidth: false,
        ),
        EteeloButton.primary(
          label: l10n.recoveryPromiseSave,
          onPressed: _confirm,
          fullWidth: false,
        ),
      ],
    );
  }
}
