import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_phone_input.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/bloc/cashier_collect_state.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_buttons.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_popin.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Nouveau payeur » (R8) : Nom *, Post-nom, Prénom *, Téléphone *, lien.
/// Il ne crée pas de tuteur : il est imprimé sur le reçu, c'est tout.
Future<CollectPayer?> showCollectNewPayerDialog(BuildContext context) =>
    showCollectPopin<CollectPayer>(context, const _NewPayerDialog());

class _NewPayerDialog extends StatefulWidget {
  const _NewPayerDialog();

  @override
  State<_NewPayerDialog> createState() => _NewPayerDialogState();
}

class _NewPayerDialogState extends State<_NewPayerDialog> {
  final _last = TextEditingController();
  final _middle = TextEditingController();
  final _first = TextEditingController();
  final _phone = TextEditingController();
  String? _link;

  @override
  void dispose() {
    for (final c in [_last, _middle, _first, _phone]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _valid =>
      _last.text.trim().isNotEmpty &&
      _first.text.trim().isNotEmpty &&
      _phone.text.trim().length > 4;

  void _save() {
    if (!_valid) return;
    final middle = _middle.text.trim();
    Navigator.of(context).pop(
      CollectPayer(
        lastName: _last.text.trim(),
        middleName: middle.isEmpty ? null : middle,
        firstName: _first.text.trim(),
        phone: _phone.text.trim(),
        relationship: _link,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final links = <(String, String)>[
      ('FATHER', l10n.relationshipFather),
      ('MOTHER', l10n.relationshipMother),
      ('UNCLE', l10n.finCollectLinkUncle),
      ('GRANDPARENT', l10n.relationshipGrandparent),
      ('SIBLING', l10n.finCollectLinkSibling),
      ('OTHER', l10n.relationshipOther),
    ];
    void refresh(_) => setState(() {});
    const gap = SizedBox(height: AppSpacing.md);
    return CollectPopin(
      overtitle: l10n.finCollectStep2Title,
      title: l10n.finCollectNewPayer,
      onSubmit: _valid ? _save : null,
      body: CollectPopinCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            EteeloTextInput(
              controller: _last,
              label: l10n.finCollectPayerLastName,
              required: true,
              autofocus: true,
              onChanged: refresh,
            ),
            gap,
            EteeloTextInput(
              controller: _middle,
              label: l10n.finCollectPayerMiddleName,
            ),
            gap,
            EteeloTextInput(
              controller: _first,
              label: l10n.finCollectPayerFirstName,
              required: true,
              onChanged: refresh,
            ),
            gap,
            EteeloPhoneInput(
              controller: _phone,
              label: l10n.finCollectPayerPhone,
              required: true,
              onChanged: refresh,
            ),
            gap,
            EteeloSelectInput<String>(
              label: l10n.finCollectPayerLink,
              value: _link,
              items: [
                for (final (v, label) in links)
                  EteeloSelectItem(value: v, label: label),
              ],
              onChanged: (v) => setState(() => _link = v),
            ),
          ],
        ),
      ),
      actions: [
        CollectButton(
          label: l10n.cancel,
          tone: CollectButtonTone.outline,
          onPressed: () => Navigator.of(context).pop(),
        ),
        CollectButton(
          label: l10n.finCollectPayerSave,
          onPressed: _valid ? _save : null,
        ),
      ],
    );
  }
}
