import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le geste principal du pied, selon l'étape.
enum AssistantPrimary { next, skip, confirm }

/// Le pied fixe (D, §04.2) : « Annuler » à la première étape, « Précédent »
/// ensuite ; l'état du brouillon court au milieu sous 760 ; « Continuer »,
/// « Passer cette étape » ou « Confirmer l'inscription » à droite.
class AssistantFooter extends StatelessWidget {
  final bool compact;
  final bool isFirst;
  final AssistantPrimary primary;
  final bool confirming;
  final VoidCallback onBack;
  final VoidCallback onPrimary;
  final Widget? saveState;

  const AssistantFooter({
    super.key,
    required this.compact,
    required this.isFirst,
    required this.primary,
    required this.confirming,
    required this.onBack,
    required this.onPrimary,
    this.saveState,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // « Annuler » à la première étape (y compris sur téléphone) ; ensuite
    // « Précédent », réduit à la flèche sous 760.
    final Widget back = compact && !isFirst
        ? IconButton(
            onPressed: confirming ? null : onBack,
            tooltip: l10n.asstPrevious,
            style: IconButton.styleFrom(
              foregroundColor: AppColors.bleuProfond,
              side: const BorderSide(color: AppColors.outlineQuiet),
              fixedSize: const Size.square(AppDimensions.minTouchTarget),
            ),
            icon: const Icon(Icons.arrow_back_rounded),
          )
        : EteeloButton.outline(
            label: isFirst ? l10n.asstCancel : l10n.asstPrevious,
            icon: isFirst ? null : Icons.arrow_back_rounded,
            onPressed: confirming ? null : onBack,
            size: EteeloButtonSize.regular,
            fullWidth: false,
          );
    final action = switch (primary) {
      AssistantPrimary.next => EteeloButton.primary(
        label: l10n.asstContinue,
        icon: Icons.arrow_forward_rounded,
        iconTrailing: true,
        onPressed: onPrimary,
        size: EteeloButtonSize.regular,
        fullWidth: false,
      ),
      AssistantPrimary.skip => EteeloButton.outline(
        label: compact ? l10n.asstSkip : l10n.asstSkipStep,
        icon: Icons.arrow_forward_rounded,
        iconTrailing: true,
        onPressed: onPrimary,
        size: EteeloButtonSize.regular,
        fullWidth: false,
      ),
      AssistantPrimary.confirm => EteeloButton.success(
        label: l10n.asstConfirm,
        loadingLabel: l10n.asstConfirming,
        isLoading: confirming,
        icon: Icons.check_circle_outline_rounded,
        onPressed: confirming ? null : onPrimary,
        size: EteeloButtonSize.regular,
        fullWidth: false,
      ),
    };
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surfaceRaised,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? AppSpacing.sm : AppSpacing.xl,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: [
              back,
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: saveState == null
                    ? const SizedBox.shrink()
                    : LayoutBuilder(
                        builder: (context, c) =>
                            c.maxWidth < AppDimensions.asstFooterSaveStateMin
                            ? const SizedBox.shrink()
                            : Center(child: saveState),
                      ),
              ),
              const SizedBox(width: AppSpacing.sm),
              if (compact)
                action
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: AppDimensions.asstFooterPrimaryMin,
                  ),
                  child: action,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
