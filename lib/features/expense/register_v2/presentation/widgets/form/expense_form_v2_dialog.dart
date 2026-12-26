import 'package:school_app_flutter/features/expense/presentation/widgets/common/expense_section_note.dart';
import 'package:school_app_flutter/core/components/motion/et_confirm_overlay.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_stamped_body.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_adaptive_dialog.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_dialog_body.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_dialog_dark_header.dart';
import 'package:school_app_flutter/core/components/keyboard/eteelo_submit_shortcut.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_declaration_form_state.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_form_model.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_form_outcome.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_form_seed.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_form_checks.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/form/expense_form_v2_fields.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

typedef ExpenseFormCapture =
    Future<CapturedDocument?> Function(BuildContext context);

/// Le formulaire d'une dépense (R8 à R10) : demander, déclarer, modifier,
/// corriger et renvoyer. Rien ne rougit avant la soumission, qui défile alors
/// jusqu'à la première erreur.
class ExpenseFormV2Dialog extends StatefulWidget {
  final ExpenseFormSeed seed;
  final List<ExpenseType> types;
  final ExchangeRate? rate;
  final DateTime today;
  final String? recordedByName;

  /// Le type « Avance / prêt au personnel », si la Paie peut en saisir le
  /// bloc R.H. : le choisir lui passe la main.
  final String? staffAdvanceTypeId;
  final VoidCallback? onStaffAdvance;

  /// Non nul si la session peut déclarer (F35).
  final ExpenseFormCapture? captureVoucher;

  /// Non nul si la session peut joindre un devis.
  final ExpenseFormCapture? captureSupporting;
  final bool visaOnDeclare;
  final ExpenseRedeclaration? redeclaration;

  /// La demande refusée repart après correction.
  final bool resending;

  /// Écrit la saisie, formulaire ouvert : `true` ⇒ tampon, puis fermeture ;
  /// `false` ⇒ il reste, rien n'est perdu. `null` : il rend la saisie.
  final Future<bool> Function(ExpenseFormOutcome outcome)? onConfirm;

  /// Le solde de la caisse ; `null` s'il est inconnu.
  final Future<int?> Function(String currency)? cashBalance;

  const ExpenseFormV2Dialog({
    super.key,
    required this.seed,
    required this.types,
    required this.rate,
    required this.today,
    this.recordedByName,
    this.staffAdvanceTypeId,
    this.onStaffAdvance,
    this.captureVoucher,
    this.captureSupporting,
    this.visaOnDeclare = false,
    this.redeclaration,
    this.resending = false,
    this.cashBalance,
    this.onConfirm,
  });

  /// Le voile ne ferme pas : une saisie est du travail non enregistré.
  static Future<ExpenseFormOutcome?> show(
    BuildContext context,
    ExpenseFormV2Dialog dialog,
  ) => showEteeloAdaptiveDialog<ExpenseFormOutcome>(
    context: context,
    barrierDismissible: false,
    builder: (_) => dialog,
  );

  @override
  State<ExpenseFormV2Dialog> createState() => _ExpenseFormV2DialogState();
}

class _ExpenseFormV2DialogState extends State<ExpenseFormV2Dialog> {
  late final _form = ExpenseFormModel(widget.seed, types: widget.types);
  late final _declaration = widget.redeclaration == null
      ? ExpenseDeclarationFormState()
      : ExpenseDeclarationFormState.redeclaring(widget.redeclaration!);
  late ExpenseMode _mode = widget.redeclaration == null
      ? ExpenseMode.authorization
      : ExpenseMode.declaration;
  final Map<ExpenseFormIssue, GlobalKey> _anchors = {
    for (final issue in ExpenseFormIssue.values) issue: GlobalKey(),
  };
  CapturedDocument? _supporting;
  bool _touched = false;
  bool _busy = false;
  bool _failed = false;

  /// Écrite : ce que le formulaire rendra, une fois le tampon posé.
  ExpenseFormOutcome? _written;

  bool get _canDeclare => widget.captureVoucher != null && !widget.seed.isEdit;
  bool get _declaring => _canDeclare && _mode == ExpenseMode.declaration;

  List<ExpenseFormIssue> get _issues => ExpenseFormChecks.of(
    _form,
    typeCode: ExpenseFormChecks.codeOf(widget.types, _form.typeId),
    missingVoucher: _declaring && !_declaration.hasVoucher,
  );

  @override
  void dispose() {
    _form.dispose();
    _declaration.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _touched = true);
    final first = _issues.firstOrNull;
    if (first != null) {
      final target = _anchors[first]!.currentContext;
      if (target != null) Scrollable.ensureVisible(target);
      return;
    }
    final content = _form.draft(recordedByName: widget.recordedByName);
    if (content == null) return;
    if (!_declaring) {
      _finish(ExpenseFormRequest(content, supporting: _supporting));
      return;
    }
    final declaration = _declaration.draft(
      content,
      visaOnDeclare: widget.visaOnDeclare,
      now: DateTime.now(),
    );
    if (declaration != null) _finish(ExpenseFormDeclaration(declaration));
  }

  Future<void> _finish(ExpenseFormOutcome outcome) async {
    final confirm = widget.onConfirm;
    if (confirm == null) return Navigator.of(context).pop(outcome);
    if (_busy) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    final written = await confirm(outcome);
    if (!mounted) return;
    // Une correction n'a pas de tampon : l'accusé de l'écran suffit.
    if (written && widget.seed.isEdit) {
      return Navigator.of(context).pop(outcome);
    }
    setState(() {
      _busy = written;
      _failed = !written;
      _written = written ? outcome : null;
    });
  }

  Future<void> _capture(
    ExpenseFormCapture take,
    void Function(CapturedDocument document) keep,
  ) async {
    final document = await take(context);
    if (mounted && document != null) setState(() => keep(document));
  }

  void _selectType(String id) {
    if (id == widget.staffAdvanceTypeId && !widget.seed.isEdit) {
      Navigator.of(context).pop();
      widget.onStaffAdvance?.call();
      return;
    }
    setState(() {
      _form.selectType(id);
      // Un dépôt sort toujours de la caisse (`BANK_DEPOSIT_REQUIRES_CASH`).
      if (ExpenseFormChecks.isBankDeposit(widget.types, id)) {
        _form.funding = ExpenseFundingSource.cash;
      }
    });
  }

  void _setMode(ExpenseMode mode) => setState(() {
    _mode = mode;
    // Les erreurs d'un circuit ne se reportent pas sur l'autre.
    _touched = false;
  });

  @override
  Widget build(BuildContext context) {
    final onSubmit = widget.types.isEmpty || _busy ? null : _submit;
    return PopScope(
      canPop: !_busy,
      child: EteeloAdaptiveDialog(
        maxWidth: AppDimensions.depSheetMaxWidth,
        clipBehavior: Clip.antiAlias,
        insetPadding: const EdgeInsets.all(AppSpacing.lg),
        child: EteeloSubmitShortcut(
          onSubmit: onSubmit,
          onCancel: () => Navigator.of(context).maybePop(),
          child: ExpenseStampedBody(
            busy: _busy,
            stamp: _stamp(),
            child: EteeloDialogBody(
              header: _header(),
              body: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                  0,
                ),
                child: _fields(),
              ),
              footer: [
                if (_failed)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    child: ExpenseSectionNote(
                      text: AppLocalizations.of(context)!.expenseWriteFailed,
                    ),
                  ),
                _footer(onSubmit),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget? _stamp() {
    final written = _written;
    if (written == null) return null;
    final l10n = AppLocalizations.of(context)!;
    return EtConfirmOverlay(
      label: written is ExpenseFormDeclaration
          ? l10n.depStampDeclared
          : l10n.depStampSubmitted,
      onDone: () => Navigator.of(context).pop(written),
    );
  }

  Widget _header() {
    final l10n = AppLocalizations.of(context)!;
    final edit = widget.seed.isEdit;
    return EteeloDialogDarkHeader(
      colors: _declaring
          ? const [AppColors.terreCuiteDark, AppColors.terreCuite]
          : null,
      eyebrow: widget.resending
          ? l10n.depFormResend
          : edit
          ? l10n.depFormEdit
          : l10n.depFormNew,
      uppercaseEyebrow: false,
      title: edit
          ? widget.seed.title
          : _declaring
          ? l10n.depFormDeclareTitle
          : l10n.depFormRequestTitle,
      titleMaxLines: 3,
      onClose: () => Navigator.of(context).pop(),
      bottom: Text(
        edit
            ? l10n.expenseFormEditSubtitle(
                widget.seed.number ?? l10n.expenseNumberPending,
              )
            : _declaring
            ? l10n.depFormDeclareHint
            : l10n.depFormRequestHint,
        style: AppTypography.bodySmall.copyWith(
          color: AppColors.textOnDark.withValues(alpha: 0.85),
        ),
      ),
    );
  }

  Widget _fields() => ExpenseFormV2Fields(
    form: _form,
    declaration: _declaration,
    types: _declaring
        ? [
            for (final type in widget.types)
              if (type.id != widget.staffAdvanceTypeId) type,
          ]
        : widget.types,
    rate: widget.rate,
    today: widget.today,
    declaring: _declaring,
    // Une redéclaration reste une déclaration (F45).
    onMode: _canDeclare && widget.redeclaration == null ? _setMode : null,
    issues: _touched ? _issues.toSet() : const {},
    anchors: _anchors,
    supporting: _supporting,
    onSupporting: widget.captureSupporting == null || widget.seed.isEdit
        ? null
        : () => _capture(widget.captureSupporting!, (d) => _supporting = d),
    onVoucher: () =>
        _capture(widget.captureVoucher!, (d) => _declaration.voucher = d),
    onType: _selectType,
    onChanged: () => setState(() {}),
    cashBalance: widget.cashBalance,
  );

  Widget _footer(VoidCallback? onSubmit) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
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
              onPressed: () => Navigator.of(context).pop(),
              fullWidth: false,
            ),
            EteeloButton.primary(
              label: widget.resending
                  ? l10n.depFormResendSubmit
                  : widget.seed.isEdit
                  ? l10n.expenseFormSaveEdit
                  : _declaring
                  ? l10n.depFormDeclare
                  : l10n.depFormSubmit,
              icon: widget.seed.isEdit && !widget.resending
                  ? Icons.check
                  : Icons.send_outlined,
              onPressed: onSubmit,
              fullWidth: false,
            ),
          ],
        ),
      ),
    );
  }
}
