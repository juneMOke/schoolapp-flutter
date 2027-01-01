import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';

/// La teinte de l'œil au repos (bleu doux).
const int _restPercent = 10;

/// Le filet de l'œil au repos.
const int _edgePercent = 20;

/// L'œil qui ouvre le détail d'une ligne : un carré arrondi bleu doux de
/// 36 dp dans une cible tactile de 48. La ligne survolée le remplit de bleu
/// plein et le grossit à 1,06 ; le focus clavier l'entoure d'or doux
/// (Finances ▸ Tableau de bord M9, Première inscription v2.1 M3).
///
/// « Survolé » se lit sur [EteeloColumnRowHover] (une ligne de
/// [EteeloColumnTableRow] à survol), ou sur [hovered] hors d'un tableau.
/// Sous `disableAnimations`, le changement est immédiat et sans
/// grossissement.
class EteeloRowEyeButton extends StatefulWidget {
  final String tooltip;
  final VoidCallback? onPressed;

  /// Force l'état survolé (ligne hors d'un tableau). `null` : la ligne le dit.
  final bool? hovered;

  /// Côté du carré dessiné.
  final double square;

  /// La ligne ENTIÈRE ouvre le même détail et fait la cible tactile : l'œil
  /// ne réserve pas ses 48 dp, et la ligne garde la hauteur de la maquette.
  /// Faux par défaut.
  final bool rowIsTarget;

  /// Fond et filet au repos ; `null` : les teintes du socle.
  final Color? restFill;
  final Color? restEdge;

  /// Fond sous le survol.
  final Color hoverFill;
  final BorderRadius borderRadius;

  const EteeloRowEyeButton({
    super.key,
    required this.tooltip,
    required this.onPressed,
    this.hovered,
    this.square = AppDimensions.rowEyeSquare,
    this.rowIsTarget = false,
    this.restFill,
    this.restEdge,
    this.hoverFill = AppColors.bleuProfond,
    this.borderRadius = AppRadius.brMd,
  });

  @override
  State<EteeloRowEyeButton> createState() => _EteeloRowEyeButtonState();
}

class _EteeloRowEyeButtonState extends State<EteeloRowEyeButton> {
  bool _self = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final motion = resultsMotion(context);
    final enabled = widget.onPressed != null;
    final filled =
        enabled &&
        (_self || (widget.hovered ?? EteeloColumnRowHover.of(context)));
    final duration = motion ? AppMotion.medium : Duration.zero;
    final ring =
        _focused &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    final button = IconButton(
      tooltip: widget.tooltip,
      onPressed: widget.onPressed,
      onHover: (h) => setState(() => _self = h),
      style: IconButton.styleFrom(
        fixedSize: Size.square(widget.square),
        minimumSize: Size.square(widget.square),
        tapTargetSize: widget.rowIsTarget
            ? MaterialTapTargetSize.shrinkWrap
            : MaterialTapTargetSize.padded,
        padding: EdgeInsets.zero,
        animationDuration: duration,
        overlayColor: Colors.transparent,
        backgroundColor: filled
            ? widget.hoverFill
            : widget.restFill ??
                  DashboardTones.teinte(AppColors.bleuArdoise, _restPercent),
        foregroundColor: filled ? AppColors.textOnDark : AppColors.bleuArdoise,
        disabledForegroundColor: AppColors.textMuted,
        shape: RoundedRectangleBorder(
          borderRadius: widget.borderRadius,
          side: ring
              ? const BorderSide(
                  color: AppColors.orDoux,
                  width: AppDimensions.rowFocusRing,
                )
              : BorderSide(
                  color: filled
                      ? widget.hoverFill
                      : widget.restEdge ??
                            DashboardTones.teinte(
                              AppColors.bleuArdoise,
                              _edgePercent,
                            ),
                ),
        ),
      ),
      icon: const Icon(
        Icons.visibility_outlined,
        size: AppDimensions.rowEyeIcon,
      ),
    );
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (f) => setState(() => _focused = f),
      child: AnimatedScale(
        scale: filled && motion ? AppDimensions.rowEyeHoverScale : 1,
        duration: duration,
        curve: AppMotion.outCurve,
        child: button,
      ),
    );
  }
}
