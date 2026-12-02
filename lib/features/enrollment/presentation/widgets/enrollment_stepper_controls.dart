import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/widgets/content_max_width.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/core/components/buttons/stepper_actions_bar.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_stepper_nav_button.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/session_write_gate.dart';

/// Pied fixe du stepper d'inscription (PARCOURS 21, maquette v1) : une seule
/// ligne — « Annuler » (1re étape) ou « Précédent » puis l'indicateur d'état à
/// gauche, « Enregistrer » ✓ et « Continuer › » à droite, en taille normale.
/// L'indicateur est masqué pour le résumé et pour l'étape Frais (lecture seule).
class EnrollmentStepperControls extends StatelessWidget {
  final int currentStep;
  final bool isLast;
  final bool isSummaryStep;
  final bool dirty;
  final bool valid;
  final bool canSave;
  final bool canContinue;
  final bool showSaveAction;
  final bool savingNow;
  final String saveLabel;
  final VoidCallback onPrevious;

  /// Sortie du parcours, offerte à la première étape (même geste que la
  /// croix de l'en-tête). `null` : pas d'« Annuler ».
  final VoidCallback? onCancel;
  final VoidCallback onSave;
  final VoidCallback onContinue;

  const EnrollmentStepperControls({
    super.key,
    required this.currentStep,
    required this.isLast,
    required this.isSummaryStep,
    required this.dirty,
    required this.valid,
    required this.canSave,
    required this.canContinue,
    required this.showSaveAction,
    required this.savingNow,
    required this.saveLabel,
    required this.onPrevious,
    this.onCancel,
    required this.onSave,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surfaceRaised,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      // Le fond de toute la largeur, les boutons alignés sur la carte d'étape.
      child: SafeArea(
        top: false,
        child: ContentMaxWidth(
          maxWidth: AppDimensions.enrollmentStepCardMaxWidth,
          heightFactor: 1,
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Téléphone : barre ultra-compacte en icônes seules (évite l'overflow
              // des 3 boutons label+icône + indicateur sur une seule ligne).
              final compact =
                  constraints.maxWidth <
                  AppBreakpoints.stepperControlsCompactMax;
              return compact ? _buildCompactBar(l10n) : _buildRegularBar(l10n);
            },
          ),
        ),
      ),
    );
  }

  /// Barre large : navigation à gauche, indicateur au centre, actions à droite,
  /// boutons avec labels (comportement d'origine).
  Widget _buildRegularBar(AppLocalizations l10n) {
    final showIndicator = !isSummaryStep && showSaveAction;

    return StepperActionsBar(
      leadingActionBuilder: currentStep > 0
          ? (_) => EteeloButton.secondary(
              label: l10n.previous,
              icon: Icons.arrow_back_rounded,
              onPressed: onPrevious,
              size: EteeloButtonSize.regular,
              fullWidth: false,
            )
          : onCancel == null
          ? null
          : (_) => EteeloButton.ghost(
              label: l10n.cancel,
              onPressed: onCancel,
              size: EteeloButtonSize.regular,
              fullWidth: false,
            ),
      centerBuilder: showIndicator
          ? (_) => _SaveStatusIndicator(status: _status)
          : null,
      trailingActionBuilders: <WidgetBuilder>[
        if (showSaveAction)
          // Au dernier step, « Enregistrer » porte l'action Valider l'inscription :
          // bouton PRIMAIRE + icône check (proéminent). Sur les étapes
          // intermédiaires, save reste secondaire (coche, maquette v1).
          // Gel READ_ONLY (ADR-010) : seul Save/Valider écrit — la navigation
          // entre étapes reste libre (consultation du brouillon).
          (_) => PermissionGate.access(
            kEnrollmentSubmitAccess,
            child: SessionWriteGate(
              child: isLast
                  ? EteeloButton.primary(
                      label: saveLabel,
                      icon: Icons.check_circle_outline,
                      onPressed: canSave ? onSave : null,
                      isLoading: savingNow,
                      size: EteeloButtonSize.regular,
                      fullWidth: false,
                    )
                  : EteeloButton.secondary(
                      label: saveLabel,
                      icon: Icons.check_rounded,
                      onPressed: canSave ? onSave : null,
                      isLoading: savingNow,
                      size: EteeloButtonSize.regular,
                      fullWidth: false,
                    ),
            ),
          ),
        // Au dernier step, le bouton Valider (Save) remplace « Terminer » — on
        // ne l'affiche donc pas en doublon.
        if (!(isLast && showSaveAction))
          (_) => EteeloButton.primary(
            label: isLast ? l10n.finish : l10n.next,
            icon: isLast
                ? Icons.check_circle_outline
                : Icons.chevron_right_rounded,
            onPressed: canContinue ? onContinue : null,
            size: EteeloButtonSize.regular,
            fullWidth: false,
          ),
      ],
    );
  }

  /// Barre compacte (téléphone) : Précédent / Enregistrer / Suivant en icônes
  /// seules (tooltips pour l'accessibilité), l'indicateur d'état est masqué.
  Widget _buildCompactBar(AppLocalizations l10n) {
    final buttons = <Widget>[
      if (currentStep > 0)
        EnrollmentStepperNavButton(
          icon: Icons.arrow_back_rounded,
          tooltip: l10n.previous,
          onPressed: onPrevious,
        ),
      if (showSaveAction)
        // Gel READ_ONLY (ADR-010) — même règle que la barre large.
        PermissionGate.access(
          kEnrollmentSubmitAccess,
          child: SessionWriteGate(
            child: EnrollmentStepperNavButton(
              // Au dernier step, « Enregistrer » porte l'action Valider l'inscription :
              // icône check PRIMAIRE (terre cuite plein) pour la rendre proéminente.
              // Sur les étapes intermédiaires, save reste secondaire (coche, maquette v1).
              icon: isLast ? Icons.check_circle_outline : Icons.check_rounded,
              tooltip: saveLabel,
              onPressed: canSave ? onSave : null,
              isLoading: savingNow,
              primary: isLast,
            ),
          ),
        ),
      if (!(isLast && showSaveAction))
        EnrollmentStepperNavButton(
          icon: isLast
              ? Icons.check_circle_outline
              : Icons.arrow_forward_rounded,
          tooltip: isLast ? l10n.finish : l10n.next,
          onPressed: canContinue ? onContinue : null,
          primary: true,
        ),
    ];

    return Row(
      // Un seul bouton (ex. Suivant seul) → ancré à droite (action primaire) ;
      // sinon réparti (Précédent à gauche, Suivant à droite).
      mainAxisAlignment: buttons.length == 1
          ? MainAxisAlignment.end
          : MainAxisAlignment.spaceBetween,
      children: buttons,
    );
  }

  _SaveUiStatus get _status {
    if (savingNow) {
      return _SaveUiStatus.saving;
    }
    if (dirty && valid) {
      return _SaveUiStatus.pending;
    }
    if (dirty && !valid) {
      return _SaveUiStatus.incomplete;
    }
    if (!dirty && valid) {
      return _SaveUiStatus.saved;
    }
    return _SaveUiStatus.idle;
  }
}

class _SaveStatusIndicator extends StatelessWidget {
  final _SaveUiStatus status;

  const _SaveStatusIndicator({required this.status});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (status == _SaveUiStatus.saving)
          SizedBox(
            width: 12,
            height: 12,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(status.color),
            ),
          )
        else
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: status.color,
              shape: BoxShape.circle,
            ),
          ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            status.message(l10n),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: status.color,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}

enum _SaveUiStatus { idle, incomplete, pending, saving, saved }

extension _SaveUiStatusX on _SaveUiStatus {
  Color get color => switch (this) {
    _SaveUiStatus.idle => AppColors.textMuted,
    _SaveUiStatus.incomplete => AppColors.textSecondary,
    _SaveUiStatus.pending => AppColors.warning,
    _SaveUiStatus.saving => AppColors.info,
    _SaveUiStatus.saved => AppColors.success,
  };

  String message(AppLocalizations l10n) => switch (this) {
    _SaveUiStatus.idle => l10n.stepSaveStateIdle,
    _SaveUiStatus.incomplete => l10n.stepSaveStateIncomplete,
    _SaveUiStatus.pending => l10n.stepSaveStatePending,
    _SaveUiStatus.saving => l10n.stepSaveStateSaving,
    _SaveUiStatus.saved => l10n.stepSaveStateSaved,
  };
}
