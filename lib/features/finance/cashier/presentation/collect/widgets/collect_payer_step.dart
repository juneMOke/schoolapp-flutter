import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/helpers/phone_number_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/bloc/cashier_collect_state.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_new_payer_dialog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Qui paie ? » (R8) : aucun payeur, un payeur connu (tuteur, personnes
/// ayant déjà payé) ou « Nouveau payeur ».
class CollectPayerStep extends StatelessWidget {
  final CollectPayer? payer;
  final List<CollectPayer> known;
  final ValueChanged<CollectPayer?> onChanged;

  const CollectPayerStep({
    super.key,
    required this.payer,
    required this.known,
    required this.onChanged,
  });

  static String nameOf(CollectPayer p) => PersonNameFormat.full(
    lastName: p.lastName,
    surname: p.middleName,
    firstName: p.firstName,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final current = payer;
    return PopupMenuButton<Object>(
      tooltip: l10n.finCollectStep2Title,
      position: PopupMenuPosition.under,
      constraints: const BoxConstraints(
        minWidth: AppDimensions.finCollectPayerMenuMin,
      ),
      onSelected: (choice) async {
        if (choice is CollectPayer) return onChanged(choice);
        if (choice == _none) return onChanged(null);
        final created = await showCollectNewPayerDialog(context);
        if (created != null) onChanged(created);
      },
      itemBuilder: (_) => [
        PopupMenuItem(value: _none, child: Text(l10n.finCollectNoPayer)),
        for (final p in known)
          PopupMenuItem(
            value: p,
            child: _PayerTile(payer: p),
          ),
        PopupMenuItem(
          value: _new,
          child: Row(
            children: [
              const Icon(Icons.person_add_alt, color: AppColors.bleuArdoise),
              const SizedBox(width: AppSpacing.sm),
              Text(l10n.finCollectNewPayer),
            ],
          ),
        ),
      ],
      child: Container(
        constraints: const BoxConstraints(
          minHeight: AppDimensions.minTouchTarget + AppSpacing.sm,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.brMd,
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: current == null
                  ? Row(
                      children: [
                        const CircleAvatar(
                          radius: AppDimensions.finCollectPayerAvatar / 2,
                          backgroundColor: AppColors.surfaceAlt,
                          child: Icon(
                            Icons.person_outline,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Flexible(
                          child: Text(
                            l10n.finCollectNoPayer,
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      ],
                    )
                  : _PayerTile(payer: current),
            ),
            const Icon(Icons.expand_more, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

const _none = 'none';
const _new = 'new';

class _PayerTile extends StatelessWidget {
  final CollectPayer payer;

  const _PayerTile({required this.payer});

  @override
  Widget build(BuildContext context) {
    final phone = payer.phone;
    return Row(
      children: [
        PersonAvatar(
          firstName: payer.firstName,
          lastName: payer.lastName,
          personId: '${payer.lastName}|${payer.firstName}|${payer.phone}',
          size: AppDimensions.finCollectPayerAvatar,
        ),
        const SizedBox(width: AppSpacing.md),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                CollectPayerStep.nameOf(payer),
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              if (phone != null)
                Text(
                  PhoneNumberFormat.display(phone),
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
