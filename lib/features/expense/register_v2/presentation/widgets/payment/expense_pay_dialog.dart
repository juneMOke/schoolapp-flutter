import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/payment/expense_pay_slip_note.dart';
import 'package:school_app_flutter/core/components/motion/et_confirm_overlay.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_stamped_body.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_adaptive_dialog.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_dialog_body.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_advance_payment.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_payment_choice.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_payment_request.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_sheet_card.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/payment/expense_pay_advance.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/payment/expense_pay_header.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/payment/expense_pay_invoice.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/payment/expense_pay_shortfall.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/payment/expense_pay_sources.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Constater le paiement » (R11) : la source, ce qui manque s'il manque de
/// l'argent, la facture, le bon à faire signer. Rend la demande, ou `null`.
class ExpensePayDialog extends StatefulWidget {
  final Expense expense;
  final String typeLabel;

  /// Lu pendant que la popin est ouverte : le solde arrive quand il arrive.
  final Future<int?> cashBalance;

  /// Les paies ouvertes à la première retenue ; vide : dépense ordinaire.
  final List<String> advanceMonths;
  final String Function(String month) monthLabel;

  /// Un dépôt en banque : l'argent sort toujours du tiroir.
  final bool cashOnly;

  /// Prend la photo de la facture ; `null` : le poste ne sait pas la joindre.
  final Future<CapturedDocument?> Function(BuildContext context)?
  captureInvoice;

  /// Écrit le paiement, popin ouverte : `true` ⇒ tampon, puis fermeture.
  /// `null` : la popin rend la demande sans rien écrire.
  final Future<bool> Function(ExpensePaymentRequest request)? onConfirm;

  const ExpensePayDialog({
    super.key,
    required this.expense,
    required this.typeLabel,
    required this.cashBalance,
    required this.monthLabel,
    this.advanceMonths = const [],
    this.captureInvoice,
    this.onConfirm,
    this.cashOnly = false,
  });

  static Future<ExpensePaymentRequest?> show(
    BuildContext context,
    ExpensePayDialog dialog,
  ) => showEteeloAdaptiveDialog<ExpensePaymentRequest>(
    context: context,
    builder: (_) => dialog,
  );

  @override
  State<ExpensePayDialog> createState() => _ExpensePayDialogState();
}

class _ExpensePayDialogState extends State<ExpensePayDialog> {
  late ExpenseFundingSource _source = widget.cashOnly
      ? ExpenseFundingSource.cash
      : widget.expense.fundingSource;
  late String _month = widget.advanceMonths.firstOrNull ?? '';
  final TextEditingController _reason = TextEditingController();
  final TextEditingController _reference = TextEditingController();
  int? _balance;
  bool _anyway = false;
  bool _acknowledged = false;
  bool _touched = false;
  CapturedDocument? _invoice;
  bool _busy = false;

  /// Payée : ce que la popin rendra, une fois le tampon posé.
  ExpensePaymentRequest? _paid;

  @override
  void initState() {
    super.initState();
    widget.cashBalance.then((value) {
      if (mounted) setState(() => _balance = value);
    });
  }

  @override
  void dispose() {
    _reason.dispose();
    _reference.dispose();
    super.dispose();
  }

  bool get _cash => _source == ExpenseFundingSource.cash;
  bool get _isAdvance => widget.advanceMonths.isNotEmpty;

  /// Ce qui manque en caisse, en centimes ; `null` si rien ne manque ou si
  /// l'on n'en sait rien.
  int? get _missing {
    final balance = _balance;
    if (!_cash || balance == null) return null;
    final gap = widget.expense.amountInCents - balance;
    return gap > 0 ? gap : null;
  }

  bool get _reasonAccepted => ExpensePaymentChoice.acceptsReason(_reason.text);

  bool get _advanceProven =>
      !_isAdvance ||
      (_cash
          ? _acknowledged
          : _reference.text.trim().length >=
                ExpenseAdvancePayment.minReferenceLength);

  Future<void> _capture() async {
    final taken = await widget.captureInvoice!(context);
    if (mounted && taken != null) setState(() => _invoice = taken);
  }

  Future<void> _submit() async {
    final short = _missing != null;
    if ((short && (!_anyway || !_reasonAccepted)) || !_advanceProven) {
      setState(() => _touched = true);
      return;
    }
    final request = ExpensePaymentRequest(
      choice: ExpensePaymentChoice(
        source: _source,
        insufficientFundsReason: short ? _reason.text.trim() : null,
      ),
      advance: _isAdvance
          ? ExpenseAdvancePayment(
              firstMonth: _month,
              debtAcknowledged: _cash && _acknowledged,
              reference: _cash ? null : _reference.text.trim(),
            )
          : null,
      invoice: _invoice,
    );
    final confirm = widget.onConfirm;
    if (confirm == null) {
      Navigator.of(context).pop(request);
      return;
    }
    setState(() => _busy = true);
    final written = await confirm(request);
    if (!mounted) return;
    // Refusé : l'écran l'explique, la popin n'a plus rien à retenir.
    if (!written) {
      Navigator.of(context).pop(request);
      return;
    }
    setState(() => _paid = request);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Une fois l'écriture partie, la popin rend toujours sa demande : la
    // facture jointe en dépend.
    return PopScope(
      canPop: !_busy,
      child: EteeloAdaptiveDialog(
        maxWidth: AppDimensions.depPayMaxWidth,
        clipBehavior: Clip.antiAlias,
        insetPadding: const EdgeInsets.all(AppSpacing.lg),
        child: ExpenseStampedBody(
          busy: _busy,
          stamp: _paid == null
              ? null
              : EtConfirmOverlay(
                  label: l10n.expenseStatusPaid,
                  sub: widget.expense.slipNumber,
                  onDone: () => Navigator.of(context).pop(_paid),
                ),
          child: EteeloDialogBody(
            header: ExpensePayHeader(
              expense: widget.expense,
              typeLabel: widget.typeLabel,
            ),
            body: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                0,
              ),
              child: _body(l10n),
            ),
            footer: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      EteeloButton.ghost(
                        label: l10n.expenseFormCancel,
                        // L'écriture partie, « Annuler » mentirait.
                        onPressed: _busy
                            ? null
                            : () => Navigator.of(context).pop(),
                        fullWidth: false,
                      ),
                      EteeloButton.primary(
                        label: l10n.depPayConfirm,
                        icon: Icons.check_circle_outline,
                        onPressed: _advanceProven && !_busy ? _submit : null,
                        isLoading: _busy,
                        fullWidth: false,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body(AppLocalizations l10n) {
    final missing = _missing;
    final currency = widget.expense.currency;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExpenseSheetCard(
          icon: Icons.account_balance_wallet_outlined,
          title: l10n.depPaySource,
          child: ExpensePaySources(
            selected: _source,
            sources: widget.cashOnly
                ? const [ExpenseFundingSource.cash]
                : ExpenseFundingSource.values,
            amount: widget.expense.money,
            cashBalanceInCents: _balance,
            onSelected: (source) => setState(() => _source = source),
          ),
        ),
        if (missing != null)
          ExpensePayShortfall(
            source: l10n.depPaySourceCash,
            available: MoneyFormat.compact(Money(_balance!, currency)),
            missing: MoneyFormat.compact(Money(missing, currency)),
            anyway: _anyway,
            reason: _reason,
            touched: _touched,
            reasonAccepted: _reasonAccepted,
            onAnyway: (value) => setState(() => _anyway = value),
            onReasonChanged: () => setState(() {}),
          ),
        if (_isAdvance)
          ExpensePayAdvance(
            cash: _cash,
            acknowledged: _acknowledged,
            reference: _reference,
            months: widget.advanceMonths,
            month: _month,
            monthLabel: widget.monthLabel,
            onAcknowledged: (value) => setState(() => _acknowledged = value),
            onReferenceChanged: () => setState(() {}),
            onMonth: (month) => setState(() => _month = month),
          ),
        if (widget.captureInvoice != null)
          ExpenseAttachmentPicker(
            title: l10n.depPayInvoice,
            hint: l10n.depPayInvoiceHint,
            addLabel: l10n.depPayInvoiceAdd,
            replaceLabel: l10n.depPayInvoiceReplace,
            document: _invoice,
            onCapture: _capture,
          ),
        ExpenseSheetCard(
          child: ExpensePaySlipNote(expense: widget.expense, cash: _cash),
        ),
      ],
    );
  }
}
