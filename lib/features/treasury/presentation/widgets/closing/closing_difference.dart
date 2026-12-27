import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_currency.dart';
import 'package:school_app_flutter/features/treasury/domain/services/cash_closing_rules.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_format.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_tones.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_amount_field.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_form_parts.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_note.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La réponse « Non » : ce qu'il y a vraiment, l'écart en direct, et sa
/// justification obligatoire (R9, R16).
class ClosingDifference extends StatelessWidget {
  final TreasuryCurrency currency;
  final int shownExpectedInCents;
  final TextEditingController declared;
  final TextEditingController justification;
  final bool enabled;
  final bool showErrors;
  final VoidCallback onChanged;
  final VoidCallback onPickYes;

  const ClosingDifference({
    super.key,
    required this.currency,
    required this.shownExpectedInCents,
    required this.declared,
    required this.justification,
    required this.enabled,
    required this.showErrors,
    required this.onChanged,
    required this.onPickYes,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cents = TreasuryAmountField.read(declared.text, currency);
    final gap = cents == null
        ? null
        : CashClosingRules.gapOf(
            shownExpectedInCents: shownExpectedInCents,
            declared: cents,
          );
    final tooShort =
        showErrors &&
        justification.text.trim().length <
            CashClosingRules.minJustificationLength;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TreasuryAmountField(
            controller: declared,
            label: l10n.treasuryDeclaredQuestion,
            currency: currency,
            enabled: enabled,
            showError: showErrors,
            onChanged: (_) => onChanged(),
          ),
          if (gap != null) ...[
            const SizedBox(height: AppSpacing.md),
            _gap(l10n, gap),
          ],
          const SizedBox(height: AppSpacing.md),
          EteeloTextInput(
            controller: justification,
            label: l10n.treasuryGapReason,
            placeholder: l10n.treasuryGapReasonHint,
            keyboardType: EteeloTextInputType.multiline,
            minLines: 2,
            maxLines: 3,
            required: true,
            enabled: enabled,
            errorText: tooShort ? l10n.treasuryGapReasonShort : null,
            onChanged: (_) => onChanged(),
          ),
          const SizedBox(height: AppSpacing.sm),
          TreasurySuggestions(
            suggestions: [l10n.treasuryGapSuggest1, l10n.treasuryGapSuggest2],
            // Une suggestion s'ajoute au texte (§14 bis).
            onPick: enabled ? _add : null,
          ),
          const SizedBox(height: AppSpacing.sm),
          TreasuryHint(l10n.treasuryGapReasonVisible),
        ],
      ),
    );
  }

  void _add(String suggestion) {
    final current = justification.text.trim();
    justification.text = current.isEmpty
        ? suggestion
        : '$current ; $suggestion';
    onChanged();
  }

  /// L'écart se dit pendant la frappe ; le lecteur d'écran l'annonce.
  Widget _gap(AppLocalizations l10n, int gap) => Semantics(
    liveRegion: true,
    child: gap == 0
        ? TreasuryNote(
            icon: Icons.check_circle_outline,
            tone: TreasuryTones.inflow,
            text: l10n.treasuryNoGap,
            action: TextButton(
              onPressed: onPickYes,
              child: Text(l10n.treasuryPickYes),
            ),
          )
        : TreasuryNote(
            icon: Icons.warning_amber_rounded,
            tone: TreasuryTones.outflow,
            text: gap < 0
                ? l10n.treasuryGapMissingBanner(
                    TreasuryFormat.signedMoney(gap, currency),
                    TreasuryFormat.money(-gap, currency),
                  )
                : l10n.treasuryGapSurplusBanner(
                    TreasuryFormat.signedMoney(gap, currency),
                    TreasuryFormat.money(gap, currency),
                  ),
          ),
  );
}
