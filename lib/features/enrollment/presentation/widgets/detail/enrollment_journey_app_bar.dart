import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/components/app_bars/dark_bar_parts.dart';
import 'package:school_app_flutter/core/components/controls/eteelo_activatable.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

class EnrollmentJourneyAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  final String modeLabel;
  final String studentDisplayName;
  final int currentStep;
  final int totalSteps;

  /// Sortie déléguée (retour ET fermeture) : la page hôte peut intercepter la
  /// sortie (ex. confirmation d'abandon d'un brouillon en cours). Null →
  /// comportement historique (pop, sinon retour à l'accueil).
  final VoidCallback? onExitRequested;

  /// Action de niveau DOSSIER (et non d'étape) : « Modifier » sur un dossier
  /// complété. Posée ici plutôt que dans le corps de l'étape parce qu'elle ne
  /// porte pas sur ce qu'on regarde, mais sur le dossier entier.
  final Widget? action;

  /// L'avatar de l'élève, posé devant son nom (la photo, modifiable selon
  /// les droits). Absent : le nom seul.
  final Widget? avatar;

  /// « Étape n sur 8 ». Faux pour la vue dossier, qui n'a pas d'étapes (V1).
  final bool showStepIndicator;

  /// La flèche seule, quand elle ne quitte pas le parcours : en modification
  /// ouverte depuis la vue dossier, elle y ramène (V12) ; la croix, elle,
  /// quitte toujours. `null` : la flèche suit [onExitRequested].
  final VoidCallback? onBackRequested;

  /// Le nom sous le sur-titre. Faux : le sur-titre seul — la vue dossier
  /// sur téléphone, où le nom est en grand dans le bandeau juste dessous
  /// (Q6).
  final bool showStudentName;

  /// La flèche de retour. Faux : la croix seule — une page ouverte en
  /// fenêtre par-dessus un écran (dossier v2.2, R15), qui n'a pas de
  /// « retour ».
  final bool showBackButton;

  /// Habillage v2.2 (opt-in, assistant) : filigrane Kuba, filet or en haut,
  /// titre plus petit.
  final bool patterned;

  const EnrollmentJourneyAppBar({
    super.key,
    required this.modeLabel,
    required this.studentDisplayName,
    required this.currentStep,
    required this.totalSteps,
    this.onExitRequested,
    this.action,
    this.avatar,
    this.showStepIndicator = true,
    this.onBackRequested,
    this.showStudentName = true,
    this.showBackButton = true,
    this.patterned = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(68);

  static void _defaultExit(BuildContext context) {
    if (context.canPop()) {
      context.pop();
      return;
    }
    context.goNamed(AppRoutesNames.home);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final goldLine = _GoldLine(fromLeft: patterned);
    final bar = Material(
      color: Colors.transparent,
      child: Container(
        decoration: patterned
            ? null
            : const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.bleuProfond, AppColors.bleuArdoise],
                ),
              ),
        child: SafeArea(
          bottom: false,
          child: SizedBox(
            height: preferredSize.height,
            child: Column(
              children: [
                if (patterned) goldLine,
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    child: Row(
                      children: [
                        if (showBackButton) ...[
                          _JourneyIconButton(
                            icon: Icons.arrow_back_rounded,
                            tooltip: onBackRequested == null
                                ? l10n.previous
                                : l10n.studentFileBackToFile,
                            onPressed:
                                onBackRequested ??
                                onExitRequested ??
                                () => _defaultExit(context),
                          ),
                          const SizedBox(width: AppSpacing.md),
                        ],
                        if (avatar != null) ...[
                          avatar!,
                          const SizedBox(width: AppSpacing.md),
                        ],
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                modeLabel.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.labelSmall.copyWith(
                                  color: AppColors.orDoux,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              if (showStudentName) ...[
                                const SizedBox(height: 2),
                                Text(
                                  studentDisplayName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style:
                                      (patterned
                                              ? AppTypography.titleMedium
                                              : AppTypography.titleLarge)
                                          .copyWith(
                                            color: AppColors.textOnDark,
                                          ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (showStepIndicator)
                          Text(
                            l10n.stepIndicator(currentStep + 1, totalSteps),
                            style: AppTypography.labelMedium.copyWith(
                              color: AppColors.textOnDark.withValues(
                                alpha: 0.78,
                              ),
                            ),
                          ),
                        if (action != null) ...[
                          const SizedBox(width: AppSpacing.md),
                          action!,
                        ],
                        const SizedBox(width: AppSpacing.md),
                        _JourneyIconButton(
                          icon: Icons.close_rounded,
                          tooltip: l10n.journeyCloseAction,
                          onPressed:
                              onExitRequested ?? () => _defaultExit(context),
                        ),
                      ],
                    ),
                  ),
                ),
                if (!patterned) goldLine,
              ],
            ),
          ),
        ),
      ),
    );
    if (!patterned) return bar;
    return Stack(
      children: [
        const Positioned.fill(child: KubaTopBarBackground()),
        bar,
      ],
    );
  }
}

/// Le filet or : sous la barre, fondu aux deux bouts ; [fromLeft] (v2.2),
/// au-dessus, plein à gauche et fondu vers la droite.
class _GoldLine extends StatelessWidget {
  final bool fromLeft;

  const _GoldLine({required this.fromLeft});

  @override
  Widget build(BuildContext context) => GoldDivider(
    height: 2,
    colors: fromLeft
        ? [AppColors.orDoux, AppColors.orDoux.withValues(alpha: 0)]
        : [
            AppColors.orDoux.withValues(alpha: 0),
            AppColors.orDoux.withValues(alpha: 0.65),
            AppColors.orDoux.withValues(alpha: 0),
          ],
  );
}

/// Un geste de la barre en tuile, comme le retour et la croix (corbeille).
class JourneyBarAction extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  const JourneyBarAction({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: onPressed == null ? 0.5 : 1,
    child: _JourneyIconButton(
      icon: icon,
      tooltip: tooltip,
      onPressed: onPressed,
    ),
  );
}

class _JourneyIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  const _JourneyIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: EteeloActivatable(
        onActivate: onPressed,
        builder: (context, highlight) => AnimatedContainer(
          duration: AppMotion.fast,
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppColors.textOnDark.withValues(
              alpha: highlight.hovered ? 0.18 : 0.10,
            ),
            borderRadius: AppRadius.brSm,
            border: highlight.focused
                ? Border.all(
                    color: AppColors.textOnDark,
                    width: AppDimensions.focusRingWidth,
                  )
                : null,
          ),
          child: Icon(icon, size: 22, color: AppColors.textOnDark),
        ),
      ),
    );
  }
}
