import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_buttons.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_popin.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/school_tablet.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Révoquer une tablette : ce que ça fait, puis le motif, exigé. Rend le
/// motif saisi, `null` si la direction renonce.
class RevokeTabletDialog extends StatefulWidget {
  final SchoolTablet tablet;

  /// C'est la tablette qu'on tient en main.
  final bool isOwn;

  const RevokeTabletDialog({
    super.key,
    required this.tablet,
    required this.isOwn,
  });

  static Future<String?> show(
    BuildContext context,
    SchoolTablet tablet, {
    required bool isOwn,
  }) => showCollectPopin<String>(
    context,
    RevokeTabletDialog(tablet: tablet, isOwn: isOwn),
  );

  @override
  State<RevokeTabletDialog> createState() => _RevokeTabletDialogState();
}

class _RevokeTabletDialogState extends State<RevokeTabletDialog> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tablet = widget.tablet;
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _reason,
      builder: (context, value, _) {
        final ready = value.text.trim().isNotEmpty;
        void submit() => Navigator.of(context).pop(value.text.trim());
        return CollectPopin(
          danger: true,
          overtitle: l10n.schoolTabletsTitle,
          title: l10n.schoolTabletRevokeTitle(tablet.code, tablet.label),
          onSubmit: ready ? submit : null,
          body: CollectPopinCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.schoolTabletRevokeEffect,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                if (widget.isOwn) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    key: const ValueKey('revoke-own-warning'),
                    l10n.schoolTabletRevokeOwnWarning,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                EteeloTextInput(
                  controller: _reason,
                  label: l10n.schoolTabletRevokeReason,
                  placeholder: l10n.schoolTabletRevokeReasonHint,
                  required: true,
                  autofocus: true,
                  capitalization: EteeloTextCapitalization.sentence,
                ),
              ],
            ),
          ),
          actions: [
            CollectButton(
              tone: CollectButtonTone.outline,
              label: l10n.schoolTabletRevokeCancel,
              onPressed: () => Navigator.of(context).pop(),
            ),
            CollectButton(
              tone: CollectButtonTone.danger,
              label: l10n.schoolTabletRevokeAction,
              icon: Icons.block_rounded,
              onPressed: ready ? submit : null,
            ),
          ],
        );
      },
    );
  }
}
