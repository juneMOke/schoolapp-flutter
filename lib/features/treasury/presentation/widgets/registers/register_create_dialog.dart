import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_register.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_currency.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_refusal.dart';
import 'package:school_app_flutter/features/treasury/domain/services/cash_register_rules.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_amount_field.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/registers/currency_choice.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_failure_note.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_form_parts.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/registers/banknote_count.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/registers/register_amount_entry.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:school_app_flutter/features/treasury/presentation/widgets/registers/register_band.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';

/// Ce que la modale enregistre ; rend la caisse créée, ou l'échec.
typedef RegisterCreate =
    Future<Either<Failure, CashRegister>> Function(
      TreasuryCurrency currency,
      String? name,
      int openingAmountInCents,
    );

/// Nouvelle caisse (C2) : la devise (une caisse par devise), le nom (vide ⇒
/// nom automatique) et ce qu'elle détient aujourd'hui (0 accepté).
Future<CashRegister?> showRegisterCreateDialog(
  BuildContext context, {
  required List<CashRegister> existing,
  required RegisterCreate onCreate,
  required BanknotesLoader banknotes,
}) => showKubaPopin<CashRegister>(
  context,
  _RegisterCreateDialog(
    existing: existing,
    onCreate: onCreate,
    banknotes: banknotes,
  ),
);

class _RegisterCreateDialog extends StatefulWidget {
  final List<CashRegister> existing;
  final RegisterCreate onCreate;
  final BanknotesLoader banknotes;

  const _RegisterCreateDialog({
    required this.existing,
    required this.onCreate,
    required this.banknotes,
  });

  @override
  State<_RegisterCreateDialog> createState() => _RegisterCreateDialogState();
}

class _RegisterCreateDialogState extends State<_RegisterCreateDialog> {
  late var _currency = CashRegisterRules.availableCurrencies(
    widget.existing,
  ).first;
  final _name = TextEditingController();
  final _amount = TextEditingController();
  var _byNotes = false;
  var _showErrors = false;
  var _saving = false;
  Failure? _failure;

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  String get _effectiveName => _name.text.trim().isEmpty
      ? CashRegisterRules.defaultName(_currency)
      : _name.text.trim();

  bool get _duplicate =>
      CashRegisterRules.isDuplicateName(_effectiveName, widget.existing) ||
      (_failure is TreasuryRefusalFailure &&
          (_failure! as TreasuryRefusalFailure).refusal ==
              TreasuryRefusal.registerNameTaken);

  /// Le nombre de billets d'une devise ne dit rien de l'autre.
  void _pick(TreasuryCurrency currency) => setState(() {
    if (_byNotes && currency != _currency) _amount.clear();
    _currency = currency;
  });

  Future<void> _save() async {
    if (_saving) return;
    final amount = TreasuryAmountField.read(_amount.text, _currency);
    if (amount == null || _duplicate) {
      setState(() => _showErrors = true);
      return;
    }
    setState(() {
      _saving = true;
      _failure = null;
    });
    final name = _name.text.trim().isEmpty ? null : _name.text.trim();
    final result = await widget.onCreate(_currency, name, amount);
    if (!mounted) return;
    result.fold(
      (failure) => setState(() {
        _saving = false;
        _failure = failure;
      }),
      Navigator.of(context).pop,
    );
  }

  /// La future carte, à chaque frappe.
  Widget _preview(AppLocalizations l10n, DateTime today) => ClipRRect(
    borderRadius: AppRadius.brLg,
    child: RegisterBand(
      name: _effectiveName,
      currency: _currency,
      pill: RegisterPill(l10n.treasuryPreview),
      amount: Text(
        TreasuryFormat.money(
          TreasuryAmountField.read(_amount.text, _currency) ?? 0,
          _currency,
        ),
        softWrap: false,
        style: AppTextStyles.moneyTabular.copyWith(
          fontWeight: FontWeight.w700,
          fontSize: AppDimensions.treasuryAmountFieldSize,
          color: DashboardTones.inkValeur,
        ),
      ),
      subline: l10n.treasuryPreviewOpening(today),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final failure = _failure;
    final nameTaken =
        failure is TreasuryRefusalFailure &&
        failure.refusal == TreasuryRefusal.registerNameTaken;
    final VoidCallback? submit = _saving || _duplicate ? null : _save;
    final today = SchoolTime.today(DateTime.now());
    return KubaPopin(
      onSubmit: submit,
      locked: _saving,
      width: AppDimensions.treasuryRegisterModalMaxWidth,
      overtitle: l10n.treasuryFormEyebrow,
      title: l10n.treasuryNewRegister,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CurrencyChoice(
            selected: _currency,
            existing: widget.existing,
            onChanged: _saving ? null : _pick,
          ),
          const SizedBox(height: AppSpacing.lg),
          EteeloTextInput(
            controller: _name,
            label: l10n.treasuryFormName,
            placeholder: CashRegisterRules.defaultName(_currency),
            enabled: !_saving,
            errorText: _duplicate ? l10n.treasuryDuplicateName : null,
            onChanged: (_) => setState(() {
              if (nameTaken) _failure = null;
            }),
          ),
          const SizedBox(height: AppSpacing.lg),
          RegisterAmountEntry(
            controller: _amount,
            label: l10n.treasuryHoldsToday,
            currency: _currency,
            loader: widget.banknotes,
            byNotes: _byNotes,
            onMode: (byNotes) => setState(() => _byNotes = byNotes),
            enabled: !_saving,
            showError: _showErrors,
            onChanged: () => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.lg),
          _preview(l10n, today),
          const SizedBox(height: AppSpacing.md),
          TreasuryHint(l10n.treasuryOneCurrencyHint(today)),
          if (failure != null && !nameTaken) ...[
            const SizedBox(height: AppSpacing.md),
            TreasuryFailureNote(failure: failure),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.treasuryCancel),
        ),
        KubaButton(
          label: l10n.treasuryCreate,
          icon: Icons.check,
          busy: _saving,
          onPressed: submit,
        ),
      ],
    );
  }
}
