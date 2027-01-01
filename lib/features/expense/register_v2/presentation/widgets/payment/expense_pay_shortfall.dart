import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_sheet_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Fonds insuffisants » : on peut payer quand même, jamais sans dire
/// pourquoi. Le motif part au fil.
class ExpensePayShortfall extends StatelessWidget {
  final String source;
  final String available;
  final String missing;
  final bool anyway;
  final TextEditingController reason;

  /// Le bouton a été touché : ce qui manque se dit alors en rouge.
  final bool touched;
  final bool reasonAccepted;
  final ValueChanged<bool> onAnyway;
  final VoidCallback onReasonChanged;

  const ExpensePayShortfall({
    super.key,
    required this.source,
    required this.available,
    required this.missing,
    required this.anyway,
    required this.reason,
    required this.touched,
    required this.reasonAccepted,
    required this.onAnyway,
    required this.onReasonChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ExpenseSheetCard(
      alert: true,
      icon: Icons.warning_amber_rounded,
      title: l10n.depPayShortTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.depPayShortBody(source, available, missing),
            style: AppTypography.bodySmall,
          ),
          CheckboxListTile(
            value: anyway,
            onChanged: (value) => onAnyway(value ?? false),
            activeColor: AppColors.error,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              l10n.depPayAnyway,
              style: AppTypography.labelLarge.copyWith(color: AppColors.error),
            ),
          ),
          if (anyway)
            EteeloTextInput(
              controller: reason,
              label: l10n.depPayReason,
              placeholder: l10n.depPayReasonHint,
              required: true,
              minLines: 2,
              maxLines: 4,
              errorText: touched && !reasonAccepted
                  ? l10n.depPayReasonRequired
                  : null,
              onChanged: (_) => onReasonChanged(),
            )
          else if (touched)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                l10n.depPayTickOrChange,
                style: AppTypography.bodySmall.copyWith(color: AppColors.error),
              ),
            ),
        ],
      ),
    );
  }
}
