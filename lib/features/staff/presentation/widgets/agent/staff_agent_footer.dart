import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/content_max_width.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le pied de la page agent, toujours visible : où en est la saisie, et les
/// gestes du mode. Sur téléphone, l'état et les gestes prennent deux rangées.
class StaffAgentFooter extends StatelessWidget {
  final StaffAgentState state;
  final bool hasChanges;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onSave;

  /// Annuler ou fermer.
  final VoidCallback onLeave;

  const StaffAgentFooter({
    super.key,
    required this.state,
    required this.hasChanges,
    required this.onPrevious,
    required this.onNext,
    required this.onSave,
    required this.onLeave,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final compact =
        MediaQuery.sizeOf(context).width <
        MediaQuery.textScalerOf(
          context,
        ).scale(AppBreakpoints.dataTableCardsMax);
    final back = state.step > 0
        ? _ghost(l10n.staffActionPrevious, Icons.arrow_back, onPrevious)
        : state.isCreating
        ? _ghost(l10n.staffActionCancel, null, onLeave)
        : null;
    final status = _Status(state: state, hasChanges: hasChanges);
    final actions = _actions(l10n);
    // En modification : « Annuler » avec l'état, au-dessus, pour que
    // « Suivant » et « Enregistrer » tiennent côte à côte.
    final cancel = state.isEditable && !state.isCreating
        ? _ghost(l10n.staffActionCancel, null, onLeave)
        : null;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.gridGap,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surfaceRaised,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: ContentMaxWidth(
          maxWidth: AppDimensions.staffAgentBodyMaxWidth,
          heightFactor: 1,
          child: compact
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        ?back,
                        if (back != null) const SizedBox(width: AppSpacing.md),
                        Expanded(child: status),
                        ?cancel,
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      alignment: WrapAlignment.end,
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: actions,
                    ),
                  ],
                )
              : Row(
                  children: [
                    ?back,
                    if (back != null) const SizedBox(width: AppSpacing.md),
                    Expanded(child: status),
                    ?cancel,
                    for (final action in actions) ...[
                      const SizedBox(width: AppSpacing.md),
                      action,
                    ],
                  ],
                ),
        ),
      ),
    );
  }

  Widget _ghost(String label, IconData? icon, VoidCallback onPressed) =>
      EteeloButton.ghost(
        label: label,
        icon: icon,
        size: EteeloButtonSize.regular,
        fullWidth: false,
        onPressed: state.saving ? null : onPressed,
      );

  List<Widget> _actions(AppLocalizations l10n) {
    final next = EteeloButton.secondary(
      label: l10n.staffActionNext,
      icon: Icons.chevron_right,
      size: EteeloButtonSize.regular,
      fullWidth: false,
      onPressed: state.saving ? null : onNext,
    );
    if (!state.isEditable) {
      return [
        if (!state.isLastStep) next,
        EteeloButton.primary(
          label: l10n.hrAgentClose,
          icon: Icons.close,
          size: EteeloButtonSize.regular,
          fullWidth: false,
          onPressed: onLeave,
        ),
      ];
    }
    if (state.isCreating && !state.isLastStep) {
      return [
        EteeloButton.primary(
          label: l10n.hrAgentContinue,
          icon: Icons.chevron_right,
          size: EteeloButtonSize.regular,
          fullWidth: false,
          onPressed: onNext,
        ),
      ];
    }
    return [
      if (!state.isCreating && !state.isLastStep) next,
      EteeloButton.primary(
        label: state.isCreating ? l10n.staffActionCreate : l10n.staffActionSave,
        icon: Icons.check,
        isLoading: state.saving,
        size: EteeloButtonSize.regular,
        fullWidth: false,
        onPressed: onSave,
      ),
    ];
  }
}

/// Où en est la page, en quelques mots précédés d'un point.
class _Status extends StatelessWidget {
  final StaffAgentState state;
  final bool hasChanges;

  const _Status({required this.state, required this.hasChanges});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (text, ink) = _content(l10n);
    if (text.isEmpty) return const SizedBox.shrink();
    return Semantics(
      container: true,
      liveRegion: true,
      child: Row(
        children: [
          ExcludeSemantics(child: Icon(Icons.circle, size: 8, color: ink)),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(
              text,
              style: AppTypography.bodySmall.copyWith(color: ink),
            ),
          ),
        ],
      ),
    );
  }

  (String, Color) _content(AppLocalizations l10n) {
    if (!state.isEditable) {
      return (l10n.hrAgentViewing, AppColors.textMutedAa);
    }
    if (state.isCreating) {
      final missing = state.tried.contains(state.step)
          ? state.errorCountOf(state.step)
          : 0;
      if (missing > 0) {
        return (l10n.hrAgentToComplete(missing), AppColors.error);
      }
      if (!state.stepHasErrors(state.step)) {
        return (l10n.hrAgentStepDone, AppColors.success);
      }
      return (l10n.hrAgentDraft, AppColors.textMutedAa);
    }
    final wrong = state.visibleErrorCount;
    if (wrong > 0) return (l10n.staffErrorsToFix(wrong), AppColors.error);
    return hasChanges
        ? (l10n.hrAgentUnsaved, AppColors.staffPartialInk)
        : ('', AppColors.textMutedAa);
  }
}
