import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/segmented_tab_filter.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_currency.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_tones.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_amount_field.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/registers/banknote_count.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce qu'une caisse détient : un montant tapé, ou compté par billetage (ici et
/// seulement ici). Le total compté remplit le montant.
///
/// Le montant retenu est toujours celui qu'on voit : passer d'une saisie à
/// l'autre garde les billets comptés, et ouvrir un billetage encore vide met
/// le montant tapé de côté.
class RegisterAmountEntry extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final TreasuryCurrency currency;
  final BanknotesLoader loader;
  final bool byNotes;
  final ValueChanged<bool> onMode;
  final bool enabled;
  final bool showError;
  final VoidCallback onChanged;

  const RegisterAmountEntry({
    super.key,
    required this.controller,
    required this.label,
    required this.currency,
    required this.loader,
    required this.byNotes,
    required this.onMode,
    required this.enabled,
    required this.showError,
    required this.onChanged,
  });

  @override
  State<RegisterAmountEntry> createState() => _RegisterAmountEntryState();
}

class _RegisterAmountEntryState extends State<RegisterAmountEntry> {
  final _counts = <TreasuryCurrency, Map<int, int>>{};
  String? _typed;

  Map<int, int> get _notes => _counts[widget.currency] ??= {};

  int get _total => _notes.entries.fold(0, (sum, e) => sum + e.key * e.value);

  @override
  void didUpdateWidget(RegisterAmountEntry oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currency != widget.currency) _typed = null;
  }

  void _setMode(bool byNotes) {
    final controller = widget.controller;
    if (byNotes == widget.byNotes) return;
    if (byNotes) {
      _typed = controller.text;
      controller.text = _total > 0
          ? TreasuryAmountField.formatForInput(_total)
          : '';
    } else if (_total == 0) {
      controller.text = _typed ?? '';
    }
    widget.onMode(byNotes);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final modes = SegmentedTabFilter<bool>(
      style: TreasuryTones.filter,
      semanticsLabel: l10n.treasuryModeLabel,
      selected: widget.byNotes,
      enabled: widget.enabled,
      onSelected: _setMode,
      options: [
        SegmentedTabOption(label: l10n.treasuryModeAmount, value: false),
        SegmentedTabOption(label: l10n.treasuryModeNotes, value: true),
      ],
    );
    if (!widget.byNotes) {
      return TreasuryAmountField(
        controller: widget.controller,
        label: widget.label,
        currency: widget.currency,
        enabled: widget.enabled,
        showError: widget.showError,
        trailing: modes,
        onChanged: (_) => widget.onChanged(),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        TreasuryAmountLabel(label: widget.label, trailing: modes),
        const SizedBox(height: AppSpacing.sm),
        BanknoteCount(
          // Chaque devise a ses propres billets.
          key: ValueKey(widget.currency),
          currency: widget.currency,
          loader: widget.loader,
          counts: _notes,
          enabled: widget.enabled,
          onTotal: (total) {
            widget.controller.text = TreasuryAmountField.formatForInput(total);
            widget.onChanged();
          },
        ),
      ],
    );
  }
}
