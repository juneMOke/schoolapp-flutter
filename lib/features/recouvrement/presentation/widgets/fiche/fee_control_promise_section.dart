import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/formatters/local_date_time_format.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/recouvrement/domain/follow_up/recovery_follow_up.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La promesse de paiement de l'élève, dans son aperçu (Recouvrement v3,
/// § 2.2) : sa date, son montant, son effet — et, pour qui tient le suivi,
/// les gestes de la poser, la modifier ou l'annuler.
class FeeControlPromiseSection extends StatelessWidget {
  /// La promesse vivante, `null` sans promesse.
  final PaymentPromise? promise;

  /// Son effet sous la règle de la vue.
  final PaymentPromiseState? state;

  /// La marque « à renvoyer » de l'élève est suspendue par elle.
  final bool suspendsMark;

  final VoidCallback onEdit;
  final VoidCallback onCancel;

  const FeeControlPromiseSection({
    super.key,
    required this.promise,
    required this.state,
    required this.suspendsMark,
    required this.onEdit,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final promise = this.promise;
    final day = promise?.promisedFor;
    final amount = promise?.amount;
    final (label, color) = switch (state) {
      PaymentPromiseState.inForce => (
        l10n.recoveryPromiseStateInForce,
        AppColors.textSecondary,
      ),
      PaymentPromiseState.broken => (
        l10n.recoveryPromiseStateBroken,
        AppColors.error,
      ),
      PaymentPromiseState.kept => (
        l10n.recoveryPromiseStateKept,
        AppColors.vertSavane,
      ),
      null => (null, AppColors.textSecondary),
    };
    return Padding(
      key: const ValueKey('fee-control-promise'),
      padding: const EdgeInsets.only(bottom: AppDimensions.spacingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.recoveryPromiseSection, style: AppTextStyles.bodyStrong),
          const SizedBox(height: AppDimensions.spacingXS),
          if (promise == null || day == null)
            Text(
              l10n.recoveryPromiseNone,
              style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
            )
          else ...[
            Wrap(
              spacing: AppDimensions.spacingS,
              children: [
                Text(
                  l10n.recoveryPromiseFor(formatLocalDay(day)),
                  style: AppTextStyles.body,
                ),
                if (label != null)
                  Text(
                    label,
                    style: AppTextStyles.bodyStrong.copyWith(color: color),
                  ),
              ],
            ),
            if (amount != null)
              Text(
                l10n.recoveryPromiseAmount(MoneyFormat.format(amount)),
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            if (promise.note case final String note)
              Text(
                note,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            if (suspendsMark)
              Text(
                l10n.recoveryMarkSuspended,
                style: AppTextStyles.caption.copyWith(color: AppColors.error),
              ),
          ],
          PermissionGate.access(
            kRecoveryFollowUpWriteAccess,
            child: Padding(
              padding: const EdgeInsets.only(top: AppDimensions.spacingXS),
              child: Wrap(
                spacing: AppDimensions.spacingS,
                runSpacing: AppDimensions.spacingXS,
                children: [
                  EteeloButton.ghost(
                    label: promise == null
                        ? l10n.recoveryPromiseAdd
                        : l10n.recoveryPromiseEdit,
                    icon: Icons.event_available_outlined,
                    onPressed: onEdit,
                    fullWidth: false,
                    size: EteeloButtonSize.compact,
                  ),
                  if (promise != null)
                    EteeloButton.ghost(
                      label: l10n.recoveryPromiseCancel,
                      icon: Icons.event_busy_outlined,
                      onPressed: onCancel,
                      fullWidth: false,
                      size: EteeloButtonSize.compact,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
