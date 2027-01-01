import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Abandonner cet encaissement ? » (R11, M11, maquette 22). Rend `true`
/// pour quitter.
///
/// [correcting] : on quitte une correction, l'origine reste valable.
Future<bool> showCollectAbandonDialog(
  BuildContext context, {
  bool correcting = false,
}) async =>
    await showKubaPopin<bool>(
      context,
      _AbandonDialog(correcting: correcting),
    ) ??
    false;

class _AbandonDialog extends StatelessWidget {
  final bool correcting;

  const _AbandonDialog({required this.correcting});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return KubaPopin(
      overtitle: correcting
          ? l10n.finCorrectInProgress
          : l10n.finCollectInProgress,
      title: correcting
          ? l10n.finCorrectAbandonTitle
          : l10n.finCollectAbandonTitle,
      danger: true,
      width: AppDimensions.finCollectAbandonWidth,
      body: KubaPopinCard(
        child: Text(
          correcting ? l10n.finCorrectAbandonBody : l10n.finCollectAbandonBody,
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ),
      actions: [
        KubaButton(
          label: correcting
              ? l10n.finCorrectAbandonStay
              : l10n.finCollectAbandonStay,
          tone: KubaButtonTone.outline,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        KubaButton(
          label: l10n.finCollectAbandonLeave,
          icon: Icons.cancel_outlined,
          tone: KubaButtonTone.danger,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}
