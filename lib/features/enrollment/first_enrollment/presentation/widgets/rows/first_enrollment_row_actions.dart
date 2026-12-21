import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_row_text.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_look.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les gestes d'une ligne. Un geste `null` est absent (pas le droit) ; un
/// geste refusé à cette ligne (hors ligne, pas encore envoyé) est grisé.
class FeRowCallbacks {
  final ValueChanged<FirstEnrollmentRow> onOpen;
  final ValueChanged<FirstEnrollmentRow>? onPrint;
  final ValueChanged<FirstEnrollmentRow>? onDeactivate;

  /// Supprimer un brouillon (R15) ; `null` sans le droit d'inscrire.
  final ValueChanged<FirstEnrollmentRow>? onDiscard;

  /// Reprendre un brouillon exige le droit d'inscrire (U7).
  final bool canResume;

  /// En ligne : l'impression n'existe qu'en ligne (contrat §4).
  final bool online;

  const FeRowCallbacks({
    required this.onOpen,
    this.onPrint,
    this.onDeactivate,
    this.onDiscard,
    this.canResume = true,
    this.online = true,
  });
}

/// Imprimer la fiche · désactiver · voir le dossier ; un brouillon a
/// « Reprendre » à la place. [withEye] : l'œil n'est pas répété là où la
/// carte le porte déjà en tête.
class FeRowActions extends StatelessWidget {
  final FirstEnrollmentRow row;
  final FeRowCallbacks callbacks;
  final bool withEye;

  const FeRowActions({
    super.key,
    required this.row,
    required this.callbacks,
    this.withEye = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (row.isDraft) {
      if (!callbacks.canResume) return const SizedBox.shrink();
      final discard = callbacks.onDiscard;
      final resume = FilledButton.icon(
        onPressed: () => callbacks.onOpen(row),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.bleuProfond,
          minimumSize: const Size(0, AppDimensions.minTouchTarget),
        ),
        iconAlignment: IconAlignment.end,
        icon: const Icon(
          Icons.arrow_forward,
          size: AppDimensions.kubaBannerActionIcon,
        ),
        label: Text(l10n.feResume),
      );
      if (discard == null || !row.isDiscardable) return resume;
      // R15 · Q17 : la corbeille en icône seule, à côté de « Reprendre » ;
      // au-dessus quand le texte agrandi ne les tient plus côte à côte.
      return Wrap(
        alignment: WrapAlignment.end,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          Semantics(
            label: l10n.feDiscardDraftSemantic(feStudentName(row)),
            excludeSemantics: true,
            child: _Square(
              icon: Icons.delete_outline_rounded,
              tooltip: l10n.feDiscardDraftTooltip,
              gesture: AppColors.error,
              gestureSoft: AppColors.gestureDangerSoft,
              onPressed: () => discard(row),
            ),
          ),
          resume,
        ],
      );
    }
    final print = callbacks.onPrint;
    final deactivate = callbacks.onDeactivate;
    return Wrap(
      alignment: WrapAlignment.end,
      children: [
        if (print != null)
          _Square(
            icon: Icons.print_outlined,
            tooltip: l10n.fePrintSheet,
            gesture: AppColors.info,
            gestureSoft: AppColors.gestureInfoSoft,
            onPressed: callbacks.online && row.isPrintable
                ? () => print(row)
                : null,
          ),
        if (deactivate != null)
          row.isSuspended
              ? _Square(
                  icon: Icons.person_remove_outlined,
                  tooltip: l10n.feAlreadyDeactivated,
                  dashed: true,
                  onPressed: null,
                )
              : _Square(
                  icon: Icons.person_remove_outlined,
                  gesture: AppColors.error,
                  gestureSoft: AppColors.gestureDangerSoft,
                  tooltip: row.isSuspendable
                      ? l10n.feDeactivate
                      : l10n.feDeactivateInProgress,
                  onPressed: row.isSuspendable ? () => deactivate(row) : null,
                ),
        if (withEye)
          _Square(
            icon: Icons.visibility_outlined,
            tooltip: l10n.feSeeFile,
            tinted: true,
            onPressed: () => callbacks.onOpen(row),
          ),
      ],
    );
  }
}

/// Le liseré d'un bouton survolé : la couleur du geste, adoucie.
const double _gestureBorderAlpha = 0.4;

/// Un bouton d'action de ligne (M4) : au survol il monte de 1 px, prend
/// une ombre et la couleur de son geste ([gesture], bleu pour imprimer,
/// rouge pour désactiver) ; à l'appui il se tasse à 0,94 ; au focus du
/// clavier, contour or doux. L'œil d'une ligne survolée se remplit de bleu,
/// grossit à 1,06 et prend une ombre (M3). Sans mouvement : les couleurs
/// seules.
class _Square extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool tinted;
  final bool dashed;
  final Color? gesture;
  final Color? gestureSoft;

  const _Square({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.tinted = false,
    this.dashed = false,
    this.gesture,
    this.gestureSoft,
  });

  @override
  State<_Square> createState() => _SquareState();
}

class _SquareState extends State<_Square> {
  final _states = WidgetStatesController();
  Set<WidgetState> _shown = const {};

  /// Survol, appui, focus : les seuls états qui changent l'allure. Le bouton
  /// pose « désactivé » pendant sa propre construction : on l'ignore.
  static const _watched = {
    WidgetState.hovered,
    WidgetState.pressed,
    WidgetState.focused,
  };

  @override
  void initState() {
    super.initState();
    _states.addListener(_changed);
  }

  void _changed() {
    final next = _states.value.intersection(_watched);
    if (!mounted || setEquals(next, _shown)) return;
    setState(() => _shown = next);
  }

  @override
  void dispose() {
    _states
      ..removeListener(_changed)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final motion = resultsMotion(context);
    final enabled = widget.onPressed != null;
    final hovered = enabled && _shown.contains(WidgetState.hovered);
    final pressed = enabled && _shown.contains(WidgetState.pressed);
    final focused = _shown.contains(WidgetState.focused);
    // Ligne survolée : l'œil se remplit, comme sur la maquette.
    final filled = widget.tinted && EteeloColumnRowHover.of(context);
    final gesture = hovered ? widget.gesture : null;
    final raised = hovered || filled;
    final radius = BorderRadius.circular(AppDimensions.filterNavRowRadius);
    final duration = motion ? AppMotion.medium : Duration.zero;
    final button = IconButton(
      tooltip: widget.tooltip,
      onPressed: widget.onPressed,
      statesController: _states,
      // Un carré compact (maquette) dans une cible tactile de 48 dp.
      style: IconButton.styleFrom(
        fixedSize: const Size.square(AppDimensions.feRowActionSquare),
        minimumSize: const Size.square(AppDimensions.feRowActionSquare),
        tapTargetSize: MaterialTapTargetSize.padded,
        padding: EdgeInsets.zero,
        animationDuration: motion ? AppMotion.medium : Duration.zero,
        foregroundColor: filled
            ? AppColors.textOnDark
            : gesture ??
                  (widget.tinted
                      ? AppColors.bleuArdoise
                      : AppColors.textPrimary),
        disabledForegroundColor: AppColors.textMuted,
        backgroundColor: filled
            ? AppColors.bleuProfond
            : hovered && widget.gestureSoft != null
            ? widget.gestureSoft
            : widget.tinted
            ? DashboardTones.teinte(AppColors.bleuArdoise, feSoftPercent)
            : AppColors.surfaceRaised,
        overlayColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: widget.dashed
              ? BorderSide.none
              : focused
              ? const BorderSide(
                  color: AppColors.orDoux,
                  width: AppDimensions.rowFocusRing,
                )
              : BorderSide(
                  color:
                      gesture?.withValues(alpha: _gestureBorderAlpha) ??
                      AppColors.border,
                ),
        ),
        shadowColor: AppColors.gestureShadow,
        elevation: raised ? AppDimensions.rowActionShadowY : 0,
      ),
      icon: Icon(widget.icon, size: AppDimensions.kubaBannerActionIcon),
    );
    final scale = !motion
        ? 1.0
        : pressed
        ? AppDimensions.rowActionPressScale
        : filled
        ? AppDimensions.rowEyeHoverScale
        : 1.0;
    final lift = motion && hovered && !pressed
        ? -AppDimensions.rowActionHoverLift
        : 0.0;
    final moving = AnimatedContainer(
      transform: Matrix4.translationValues(0, lift, 0),
      duration: duration,
      curve: AppMotion.outCurve,
      child: AnimatedScale(
        scale: scale,
        duration: widget.tinted && motion ? AppMotion.standard : duration,
        curve: AppMotion.outCurve,
        child: button,
      ),
    );
    if (!widget.dashed) return moving;
    // Élève déjà désactivé : l'icône inactive en pointillé (§4.3).
    return CustomPaint(
      foregroundPainter: DashedRRectPainter(
        color: AppColors.textMuted,
        borderRadius: radius,
      ),
      child: moving,
    );
  }
}
