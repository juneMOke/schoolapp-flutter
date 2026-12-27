import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'en-tête d'une fenêtre de pointage au motif kuba. Donné à une modale de
/// présence, il remplace son cadre ; sans lui, elle garde celui de l'appel.
class PresencePopinHead {
  final String overtitle;
  final String title;
  final double width;

  const PresencePopinHead({
    required this.overtitle,
    required this.title,
    this.width = AppDimensions.presencePopinNarrow,
  });
}

/// Le cadre kuba d'une saisie de pointage : à gauche le geste qui efface, à
/// droite Annuler et le geste principal. Sans [onClear] ni [canSubmit], seuls
/// restent les boutons utiles.
class PresencePopin extends StatelessWidget {
  final PresencePopinHead head;
  final Widget body;
  final String? submitLabel;
  final IconData submitIcon;

  /// `null` : la saisie n'est pas encore complète, le bouton s'éteint.
  final VoidCallback? onSubmit;
  final String? clearLabel;
  final VoidCallback? onClear;
  final String? dismissLabel;

  const PresencePopin({
    super.key,
    required this.head,
    required this.body,
    this.submitLabel,
    this.submitIcon = Icons.check,
    this.onSubmit,
    this.clearLabel,
    this.onClear,
    this.dismissLabel,
  });

  @override
  Widget build(BuildContext context) {
    final submitLabel = this.submitLabel;
    final clearLabel = this.clearLabel;
    return KubaPopin(
      overtitle: head.overtitle.toUpperCase(),
      title: head.title,
      width: head.width,
      onSubmit: submitLabel == null ? null : onSubmit,
      body: body,
      actions: [
        if (clearLabel != null)
          KubaButton(
            label: clearLabel,
            tone: KubaButtonTone.caution,
            height: AppDimensions.minTouchTarget,
            onPressed: onClear,
          ),
        KubaButton(
          label:
              dismissLabel ?? AppLocalizations.of(context)!.presenceMarkCancel,
          tone: KubaButtonTone.outline,
          height: AppDimensions.minTouchTarget,
          onPressed: () => Navigator.of(context).pop(),
        ),
        if (submitLabel != null)
          KubaButton(
            label: submitLabel,
            icon: submitIcon,
            height: AppDimensions.minTouchTarget,
            onPressed: onSubmit,
          ),
      ],
    );
  }
}
