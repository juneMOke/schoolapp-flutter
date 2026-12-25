import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_gesture.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/detail/expense_reason_dialog.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_sheet_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Refuser ou signaler, sous la frise de la fiche (R12) : le motif est
/// obligatoire, trois sont proposés.
class ExpenseSheetReason extends StatefulWidget {
  /// `refuse` ou `flag`.
  final ExpenseGesture gesture;
  final VoidCallback onCancel;
  final ValueChanged<String> onConfirm;

  /// Les mots d'un autre écran que la fiche ; `null` : ceux de la fiche.
  final String? title;
  final String? hint;
  final String? missing;
  final String? confirm;
  final List<String>? suggestions;
  final String initial;

  const ExpenseSheetReason({
    super.key,
    required this.gesture,
    required this.onCancel,
    required this.onConfirm,
    this.title,
    this.hint,
    this.missing,
    this.confirm,
    this.suggestions,
    this.initial = '',
  });

  @override
  State<ExpenseSheetReason> createState() => _ExpenseSheetReasonState();
}

class _ExpenseSheetReasonState extends State<ExpenseSheetReason> {
  late final TextEditingController _reason = TextEditingController(
    text: widget.initial,
  );
  bool _missing = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _use(String suggestion) {
    _reason.text = suggestion;
    setState(() => _missing = false);
  }

  void _confirm() {
    final reason = _reason.text.trim();
    if (reason.isEmpty) {
      setState(() => _missing = true);
      return;
    }
    widget.onConfirm(reason);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final refuse = widget.gesture == ExpenseGesture.refuse;
    final suggestions =
        widget.suggestions ??
        (refuse
            ? [
                l10n.expenseRefusalSuggestionQuote,
                l10n.expenseRefusalSuggestionAmount,
                l10n.expenseRefusalSuggestionDuplicate,
              ]
            : [
                l10n.expenseFlagSuggestionQuote,
                l10n.expenseFlagSuggestionVoucher,
                l10n.expenseFlagSuggestionApproval,
              ]);
    return ExpenseSheetCard(
      alert: true,
      icon: refuse ? Icons.cancel_outlined : Icons.warning_amber_rounded,
      title:
          widget.title ??
          (refuse ? l10n.expenseRefusalTitle : l10n.expenseFlagTitle),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EteeloTextInput(
            controller: _reason,
            label: refuse
                ? l10n.expenseRefusalReasonLabel
                : l10n.expenseFlagReasonLabel,
            placeholder:
                widget.hint ??
                (refuse
                    ? l10n.expenseRefusalReasonHint
                    : l10n.expenseFlagReasonHint),
            required: true,
            autofocus: true,
            minLines: 2,
            maxLines: 4,
            errorText: _missing
                ? widget.missing ?? l10n.depPayReasonRequired
                : null,
            onChanged: (_) {
              if (_missing) setState(() => _missing = false);
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final suggestion in suggestions)
                ExpenseReasonChip(
                  label: suggestion,
                  ink: AppColors.error,
                  border: AppColors.feeStatusDueBorder,
                  onTap: () => _use(suggestion),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              EteeloButton.ghost(
                label: l10n.expenseFormCancel,
                onPressed: widget.onCancel,
                fullWidth: false,
              ),
              EteeloButton.danger(
                label:
                    widget.confirm ??
                    (refuse
                        ? l10n.expenseRefusalConfirm
                        : l10n.expenseFlagConfirm),
                icon: refuse
                    ? Icons.cancel_outlined
                    : Icons.warning_amber_rounded,
                onPressed: _confirm,
                fullWidth: false,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
