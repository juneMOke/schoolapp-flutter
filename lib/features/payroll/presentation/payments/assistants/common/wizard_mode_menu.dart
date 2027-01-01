import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/common/payroll_payout_proof.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le mode prévu d'un agent, qui se change sur sa ligne.
class WizardModeMenu extends StatelessWidget {
  final PayoutMode mode;
  final String name;
  final ValueChanged<PayoutMode> onChanged;

  const WizardModeMenu({
    super.key,
    required this.mode,
    required this.name,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PopupMenuButton<PayoutMode>(
      tooltip: l10n.payrollWizardModeOf(name),
      initialValue: mode,
      onSelected: onChanged,
      itemBuilder: (_) => [
        for (final value in PayoutMode.values)
          PopupMenuItem(
            value: value,
            height: AppDimensions.minTouchTarget,
            child: _line(l10n, value),
          ),
      ],
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppDimensions.minTouchTarget,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: _line(l10n, mode)),
            const Icon(
              Icons.arrow_drop_down_rounded,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  static Widget _line(AppLocalizations l10n, PayoutMode mode) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: AppSpacing.sm,
    children: [
      Icon(
        PayrollPayoutProof.iconOf(mode),
        size: AppDimensions.payKindIcon,
        color: AppColors.textSecondary,
      ),
      Flexible(
        child: Text(
          PayrollLabels.mode(l10n, mode),
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ),
    ],
  );
}
