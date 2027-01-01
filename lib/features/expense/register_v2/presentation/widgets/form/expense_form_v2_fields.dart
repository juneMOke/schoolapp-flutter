import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/form/expense_form_balance.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/common/expense_section_note.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_recurrence_labels.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/form/expense_form_recurrence.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_date_input.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_declaration_form_state.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_form_model.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/form/expense_disbursement_notice.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_form_checks.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/form/expense_circuit_choice.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/form/expense_form_category.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/form/expense_form_money.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/payment/expense_pay_invoice.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les champs, dans l'ordre de la maquette : circuit, pièce, quoi, combien,
/// d'où.
class ExpenseFormV2Fields extends StatelessWidget {
  final ExpenseFormModel form;
  final ExpenseDeclarationFormState declaration;
  final List<ExpenseType> types;
  final ExchangeRate? rate;
  final DateTime today;
  final bool declaring;

  /// `null` : le circuit ne se choisit pas.
  final ValueChanged<ExpenseMode>? onMode;
  final Set<ExpenseFormIssue> issues;
  final Map<ExpenseFormIssue, GlobalKey> anchors;
  final CapturedDocument? supporting;
  final VoidCallback? onSupporting;
  final VoidCallback onVoucher;
  final ValueChanged<String> onType;
  final VoidCallback onChanged;
  final Future<int?> Function(String currency)? cashBalance;

  const ExpenseFormV2Fields({
    super.key,
    required this.form,
    required this.declaration,
    required this.types,
    required this.rate,
    required this.today,
    required this.declaring,
    required this.onMode,
    required this.issues,
    required this.anchors,
    required this.supporting,
    required this.onSupporting,
    required this.onVoucher,
    required this.onType,
    required this.onChanged,
    this.cashBalance,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const gap = SizedBox(height: AppSpacing.gridGap);
    final onMode = this.onMode;
    final misc =
        ExpenseFormChecks.codeOf(types, form.typeId) ==
        ExpenseFormChecks.miscCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (onMode != null) ...[
          ExpenseCircuitChoice(
            mode: declaring
                ? ExpenseMode.declaration
                : ExpenseMode.authorization,
            onChanged: onMode,
          ),
          gap,
        ],
        if (form.seed.recurrenceDueDate case final due?) ...[
          ExpenseSectionNote(
            text: l10n.depRecPreparing(
              ExpenseRecurrenceLabels.day(context, due),
            ),
          ),
          gap,
        ],
        if (types.isEmpty) ...[
          Text(
            l10n.expenseFormNoTypes,
            style: AppTypography.bodySmall.copyWith(color: AppColors.error),
          ),
          gap,
        ],
        ..._paper(l10n),
        EteeloTextInput(
          key: anchors[ExpenseFormIssue.title],
          controller: form.title,
          label: l10n.expenseFormTitle,
          placeholder: l10n.expenseFormTitlePlaceholder,
          required: true,
          capitalization: EteeloTextCapitalization.sentence,
          errorText: issues.contains(ExpenseFormIssue.title)
              ? l10n.depFormTitleRequired
              : null,
          onChanged: (_) => onChanged(),
        ),
        gap,
        EteeloTextInput(
          key: anchors[ExpenseFormIssue.precision],
          controller: form.description,
          label: misc ? l10n.depFormPrecision : l10n.depFormJustification,
          placeholder: l10n.depFormJustificationHint,
          required: misc,
          keyboardType: EteeloTextInputType.multiline,
          minLines: 3,
          maxLines: 5,
          errorText: issues.contains(ExpenseFormIssue.precision)
              ? l10n.depFormPrecisionRequired
              : null,
          onChanged: (_) => onChanged(),
        ),
        gap,
        ExpenseFormCategory(types: types, typeId: form.typeId, onType: onType),
        gap,
        // Une déclaration est datée de son enregistrement (R9).
        if (!declaring) ...[
          Align(
            alignment: Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppDimensions.expenseFormDateMaxWidth,
              ),
              child: EteeloDateInput(
                label: l10n.expenseFormDate,
                required: true,
                value: form.date,
                firstDate: DateTime(today.year - 10),
                lastDate: today,
                onChanged: (value) {
                  if (value == null) return;
                  form.date = value;
                  onChanged();
                },
              ),
            ),
          ),
          gap,
        ],
        ExpenseFormMoney(
          form: form,
          rate: rate,
          declaring: declaring,
          bankDeposit: ExpenseFormChecks.isBankDeposit(types, form.typeId),
          amountKey: anchors[ExpenseFormIssue.amount],
          amountMissing: issues.contains(ExpenseFormIssue.amount),
          onChanged: onChanged,
        ),
        gap,
        // Un dépôt en banque ne se répète pas (`RECURRENCE_NOT_ALLOWED`).
        if (form.seed.canRecur &&
            !ExpenseFormChecks.isBankDeposit(types, form.typeId))
          ExpenseFormRecurrence(
            frequency: form.frequency,
            date: declaring
                // Redéclarée, la série part du jour où l'argent est sorti.
                ? declaration.redeclaredAt?.toLocal() ?? today
                : form.date,
            onChanged: (value) {
              form.frequency = value;
              onChanged();
            },
          ),
      ],
    );
  }

  /// La photo du bon et l'accord d'une déclaration, ou la pièce facultative
  /// d'une demande.
  List<Widget> _paper(AppLocalizations l10n) {
    final onSupporting = this.onSupporting;
    if (!declaring) {
      return [
        if (onSupporting != null)
          ExpenseAttachmentPicker(
            title: l10n.depFormSupporting,
            hint: l10n.depFormSupportingHint,
            addLabel: l10n.depFormAttach,
            replaceLabel: l10n.depPayInvoiceReplace,
            document: supporting,
            onCapture: onSupporting,
          ),
      ];
    }
    final cashBalance = this.cashBalance;
    return [
      if (cashBalance != null && form.funding == ExpenseFundingSource.cash)
        ExpenseFormBalance(
          currency: form.currency,
          amountInCents: form.cents,
          read: cashBalance,
        ),
      KeyedSubtree(
        key: anchors[ExpenseFormIssue.voucher],
        child: ExpenseAttachmentPicker(
          title: l10n.expenseVoucherLabel,
          hint: l10n.depFormVoucherHint,
          error: issues.contains(ExpenseFormIssue.voucher)
              ? l10n.expenseVoucherRequired
              : null,
          addLabel: l10n.depPayInvoiceAdd,
          replaceLabel: l10n.depPayInvoiceReplace,
          document: declaration.voucher,
          onCapture: onVoucher,
          below: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm + 2,
            children: [
              EteeloTextInput(
                controller: declaration.note,
                label: l10n.expenseDeclarationNoteLabel,
                placeholder: l10n.expenseDeclarationNotePlaceholder,
                capitalization: EteeloTextCapitalization.sentence,
              ),
              ExpenseDisbursementNotice(redeclaredAt: declaration.redeclaredAt),
            ],
          ),
        ),
      ),
    ];
  }
}
