import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/widgets/receipt_sheet_choice_chip.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « L'argent est-il rendu au parent ? » : la réponse décide de la caisse
/// (`cashMoved`). Rien n'est présélectionné : c'est la caissière qui le dit,
/// jamais l'app à sa place.
class ReceiptSheetRefund extends StatelessWidget {
  final bool? refunded;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  const ReceiptSheetRefund({
    super.key,
    required this.refunded,
    required this.enabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text.rich(
          TextSpan(
            text: l10n.finDashRefundQuestion,
            children: const [
              TextSpan(
                text: ' *',
                style: TextStyle(color: AppColors.finDashCancel),
              ),
            ],
          ),
          style: AppTypography.bodySmall.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.financeInk,
          ),
        ),
        Semantics(
          label: l10n.finDashRefundQuestion,
          container: true,
          child: Wrap(
            spacing: AppSpacing.tight,
            runSpacing: isMousePlatform(context) ? AppSpacing.tight : 0,
            children: [
              for (final (value, label) in [
                (true, l10n.finDashRefundYes),
                (false, l10n.finDashRefundNo),
              ])
                ReceiptChoiceChip(
                  label: label,
                  selected: refunded == value,
                  tone: AppColors.finDashCancel,
                  onSelected: enabled ? () => onChanged(value) : null,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
