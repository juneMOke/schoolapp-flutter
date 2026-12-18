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

  const EteeloRowEyeButton({
    super.key,
    required this.tooltip,
    required this.onPressed,
    this.hovered,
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
        fixedSize: const Size.square(AppDimensions.rowEyeSquare),
        minimumSize: const Size.square(AppDimensions.rowEyeSquare),
        tapTargetSize: MaterialTapTargetSize.padded,
        padding: EdgeInsets.zero,
        animationDuration: duration,
        overlayColor: Colors.transparent,
        backgroundColor: filled
            ? AppColors.bleuProfond
            : DashboardTones.teinte(AppColors.bleuArdoise, _restPercent),
        foregroundColor: filled ? AppColors.textOnDark : AppColors.bleuArdoise,
        disabledForegroundColor: AppColors.textMuted,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.brMd,
          side: ring
              ? const BorderSide(
                  color: AppColors.orDoux,
                  width: AppDimensions.rowFocusRing,
                )
              : BorderSide(
                  color: filled
                      ? AppColors.bleuProfond
                      : DashboardTones.teinte(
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
